% LINK_WALKTHROUGH  End-to-end trace of one short packet through the full
%                   pulse-shaped link, printing each stage so the signal
%                   path is easy to follow. No figure -- console only.

addpath(fullfile(fileparts(mfilename('fullpath')), '..', 'src'));

M       = 16;
ebn0_db = 14;
beta    = 0.25;
span    = 8;
sps     = 4;
k       = log2(M);

fprintf('Digital comms link  |  16-QAM, RRC beta=%.2f, sps=%d, Eb/N0=%d dB\n', ...
        beta, sps, ebn0_db);
fprintf('---------------------------------------------------------------\n');

% 1. Source bits
nSym = 2000;
bits = randi([0 1], k * nSym, 1);
fprintf('1. source           : %d bits (%d symbols)\n', numel(bits), nSym);

% 2. Gray map to symbols
[sym, C] = modulate(bits, M);
fprintf('2. gray map         : avg symbol energy = %.4f\n', mean(abs(sym).^2));

% 3. RRC pulse shaping (TX)
h             = rrcosine(beta, span, sps);
up            = zeros(nSym * sps, 1);
up(1:sps:end) = sym;
tx            = conv(up, h);
fprintf('3. pulse shape      : %d taps, %d output samples\n', numel(h), numel(tx));

% 4. AWGN channel
rxWave = awgnChannel(tx, ebn0_db, k);
fprintf('4. channel          : AWGN added\n');

% 5. Matched filter + symbol-rate sampling
mf    = conv(rxWave, h);
delay = span * sps;
idx   = (delay + 1) + (0:nSym-1) * sps;
rxSym = mf(idx);
evm   = sqrt(mean(abs(rxSym - sym).^2)) * 100;
fprintf('5. matched filter   : sampled %d symbols, EVM = %.2f%%\n', nSym, evm);

% 6. Demap and score
rxBits = demodulate(rxSym, M);
nErr   = sum(rxBits ~= bits);
fprintf('6. demap            : %d bit errors  (BER = %.2e)\n', ...
        nErr, nErr / numel(bits));
fprintf('   theory at this Eb/N0                (BER = %.2e)\n', ...
        theoryBER(M, ebn0_db, 'awgn'));
