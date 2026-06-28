function [y, N0] = awgnChannel(x, ebn0_db, k)
%AWGNCHANNEL  Add complex AWGN for a target Eb/N0.
%   [y, N0] = AWGNCHANNEL(x, ebn0_db, k) adds circularly-symmetric complex
%   Gaussian noise to X for an energy-per-bit-to-noise-density ratio of
%   EBN0_DB decibels, where K = log2(M) is the number of bits per symbol.
%
%   Convention: symbols are unit average energy (Es = 1), so Eb = 1/k and
%   the complex noise variance is N0 = Es / (k * Eb/N0) = 1 / (k * Eb/N0).
%   With a unit-energy matched filter this same per-sample variance gives the
%   correct post-detection Es/N0 for both symbol-rate and oversampled inputs.

    ebn0 = 10.^(ebn0_db / 10);
    N0   = 1 ./ (k * ebn0);
    n    = sqrt(N0 / 2) .* (randn(size(x)) + 1j * randn(size(x)));
    y    = x + n;
end
