function [sym, C] = modulate(bits, M)
%MODULATE  Map a bit stream to Gray-coded BPSK/QPSK/M-QAM symbols.
%   [sym, C] = MODULATE(bits, M) groups BITS into log2(M)-bit symbols
%   (most-significant bit first) and maps each group to the corresponding
%   point of the unit-energy Gray constellation C = grayMap(M).
%
%   numel(bits) must be a multiple of log2(M).
%
%   See also GRAYMAP, DEMODULATE.

    [C, k] = grayMap(M);
    bits   = bits(:);

    if mod(numel(bits), k) ~= 0
        error('modulate:length', ...
            'Number of bits (%d) must be a multiple of k=log2(M)=%d.', ...
            numel(bits), k);
    end

    % Each column of B is one symbol's k bits (MSB in row 1).
    B   = reshape(bits, k, []);
    w   = 2.^(k - 1:-1:0).';          % MSB-first weights
    idx = (w.' * B).';                % integer label per symbol, 0..M-1
    sym = C(idx + 1);
end
