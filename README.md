# Digital Comms Simulator

A complete digital radio link built from first principles in base MATLAB — **no Communications Toolbox, no DSP System Toolbox**. Gray-coded BPSK / QPSK / M-QAM, AWGN and flat-Rayleigh channels, root-raised-cosine pulse shaping, and a Monte-Carlo bit-error-rate engine whose every curve is checked against closed-form theory.

Every block — the Gray mapper, the RRC filter, the channels, even the Q-function — is implemented by hand so the whole signal path is visible and auditable. It runs unmodified in **MATLAB** and **GNU Octave**.

![AWGN BER](docs/figures/ber_awgn.png)

> Markers are Monte-Carlo measurements; solid lines are theory. BPSK and QPSK coincide, exactly as Gray coding predicts.

---

## The link

```
bits → Gray map → RRC pulse shape → channel → matched filter → sample → demap → bits
       (modulate)   (rrcosine)      (AWGN /    (rrcosine)      (peak)   (demodulate)
                                     Rayleigh)
```

The same model drives the scope animation on [aylinkirbas.dev](https://aylinkirbas.dev).

## What it shows

**The waterfalls land on theory.** Measured BER over AWGN tracks the analytic curves across more than four decades:

| Eb/N0 | BPSK (sim) | BPSK (theory) | 16-QAM (sim) | 16-QAM (theory) |
|:-----:|:----------:|:-------------:|:------------:|:---------------:|
| 4 dB  | 1.29e-02   | 1.25e-02      | 5.91e-02     | 5.86e-02        |
| 8 dB  | 1.91e-04   | 1.91e-04      | 9.08e-03     | 9.25e-03        |
| 12 dB | below floor* | 9.01e-09    | 1.42e-04     | 1.39e-04        |

<sub>*At 12 dB, BPSK BER ≈ 1e-8 needs ~1e9 bits to measure; the default run stops well before that.</sub>

**Pulse shaping is genuinely ISI-free.** Drive the full upsample → RRC → AWGN → matched-filter → downsample chain (`pulseShape = true`) and the BER still overlays theory — the RRC pair is Nyquist, so the shaping costs nothing in error rate. The eye confirms it in the time domain:

![Eye diagram](docs/figures/eye_diagram.png)

**Fading hurts the way it should.** Flat Rayleigh fading turns the steep AWGN waterfall into a slow ~1/SNR decay; both modulations match their closed forms:

![Rayleigh BER](docs/figures/ber_rayleigh.png)

**The constellation stays clean and Gray-labelled.** 16-QAM at 18 dB, decision clusters tight around each ideal point:

![16-QAM constellation](docs/figures/constellation.png)

---

## Quick start

**MATLAB**

```matlab
setup                                   % adds src/ to the path
ber = simulateBER(16, 0:2:14);          % 16-QAM over AWGN
theory = theoryBER(16, 0:2:14, 'awgn');
```

**Octave**

```bash
octave --quiet --eval "setup; ber = simulateBER(16, 0:2:14)"
```

Reproduce every figure above:

```matlab
setup
run examples/ber_awgn.m
run examples/ber_rayleigh.m
run examples/constellation_demo.m
run examples/eye_diagram.m
run examples/link_walkthrough.m     % prints a single packet, stage by stage
```

`link_walkthrough` traces one packet end to end:

```
1. source           : 8000 bits (2000 symbols)
2. gray map         : avg symbol energy = 0.9980
3. pulse shape      : 33 taps, 8032 output samples
4. channel          : AWGN added
5. matched filter   : sampled 2000 symbols, EVM = 10.11%
6. demap            : 0 bit errors  (BER = 0.00e+00)
```

---

## Repository layout

```
src/
  grayMap.m          Gray-coded, unit-energy constellation (BPSK/QPSK/square QAM)
  gray2bin.m         binary-reflected Gray decode
  modulate.m         bits → symbols
  demodulate.m       ML (minimum-distance) symbols → bits
  rrcosine.m         root-raised-cosine taps, unit energy
  awgnChannel.m      complex AWGN at a target Eb/N0
  rayleighChannel.m  flat Rayleigh fading + AWGN (perfect-CSI ready)
  qfun.m             Gaussian Q-function via erfc (no toolbox)
  theoryBER.m        closed-form BER references
  simulateBER.m      Monte-Carlo engine (error-target stopping, optional RRC chain)
examples/            five runnable scripts that regenerate the figures
tests/runtests.m     13 self-checks; non-zero exit on failure (CI-ready)
docs/figures/        committed PNGs used above
```

## Design notes

- **Energy bookkeeping.** Constellations are normalised to unit average symbol energy, so `Es = 1`, `Eb = 1/log2(M)`, and the complex noise variance is `N0 = 1/(k·Eb/N0)`. With unit-energy matched filtering the same per-sample variance gives the correct post-detection SNR for both symbol-rate and oversampled signals — which is why the pulse-shaped link lands on theory with no fudge factor.
- **Gray coding by construction.** Each QAM axis is an independent Gray-coded PAM, so nearest neighbours differ in exactly one bit. `tests/runtests.m` verifies this directly for 16- and 64-QAM.
- **Honest theory.** BPSK/QPSK use exact expressions; square M-QAM uses the standard Gray nearest-neighbour approximation, which is tight in the waterfall region and drifts a little at very low SNR — visible and expected, not hidden.

## Theory reference

AWGN:

- BPSK / QPSK: `Pb = Q(√(2·Eb/N0))`
- Square M-QAM: `Pb ≈ (4/k)(1 − 1/√M)·Q(√(3k/(M−1)·Eb/N0))`, `k = log2 M`

Flat Rayleigh, coherent with perfect CSI (average Eb/N0 = γ):

- BPSK / QPSK: `Pb = ½(1 − √(γ/(1+γ)))`
- Square M-QAM: `Pb ≈ (2/k)(1 − 1/√M)(1 − √(c/(1+c)))`, `c = 1.5k·γ/(M−1)`

## Tests

```bash
octave --quiet --eval "addpath('tests'); runtests"
```

Round-trip integrity, unit energy, the Gray one-bit property, RRC unit-energy + Nyquist zero-ISI, and BER-vs-theory agreement for AWGN (BPSK/QPSK/16-QAM), the full RRC link, and Rayleigh — 13 checks, all gating.

## License

MIT — see [LICENSE](LICENSE).
