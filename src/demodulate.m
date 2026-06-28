function bits = demodulate(rx, M)
%DEMODULATE  Maximum-likelihood (minimum-distance) demapper for Gray QAM.
%   bits = DEMODULATE(rx, M) returns the bit stream recovered from the
%   received symbols RX by choosing, for each sample, the nearest point of
%   the Gray constellation grayMap(M) and emitting its k = log2(M) bit label
%   (most-significant bit first).
%
%   In AWGN with equally likely symbols, minimum-distance detection is the
%   ML / MAP-optimal decision rule. Processing is chunked so memory stays
%   bounded for long Monte-Carlo runs.
%
%   See also GRAYMAP, MODULATE.

    [C, k] = grayMap(M);
    rx     = rx(:);
    N      = numel(rx);

    idx        = zeros(N, 1);
    chunk      = 50000;                 % bound the N-by-M distance matrix
    Crow       = C.';                   % 1-by-M
    for s = 1:chunk:N
        e        = min(s + chunk - 1, N);
        d        = abs(rx(s:e) - Crow); % broadcast -> (e-s+1)-by-M
        [~, j]   = min(d, [], 2);       % nearest point, 1..M
        idx(s:e) = j - 1;               % label 0..M-1
    end

    % Expand integer labels to bits, MSB first.
    B = zeros(N, k);
    for i = 1:k
        B(:, i) = bitget(idx, k - i + 1);
    end
    bits = reshape(B.', [], 1);
end
