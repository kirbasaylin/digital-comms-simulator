function [y, h, N0] = rayleighChannel(x, ebn0_db, k)
%RAYLEIGHCHANNEL  Flat Rayleigh fading plus AWGN (per-symbol independent).
%   [y, h, N0] = RAYLEIGHCHANNEL(x, ebn0_db, k) returns y = h.*x + n, where h
%   is unit-power circularly-symmetric complex Gaussian fading (|h| Rayleigh,
%   E|h|^2 = 1) drawn independently per sample, and n is complex AWGN scaled
%   for an average Eb/N0 of EBN0_DB dB with K = log2(M) bits/symbol.
%
%   The fading coefficients h are returned so a coherent receiver with
%   perfect channel-state information can equalise via y ./ h before
%   detection. This models fully-interleaved (fast) fading.

    ebn0 = 10.^(ebn0_db / 10);
    N0   = 1 ./ (k * ebn0);
    h    = (randn(size(x)) + 1j * randn(size(x))) / sqrt(2);   % E|h|^2 = 1
    n    = sqrt(N0 / 2) .* (randn(size(x)) + 1j * randn(size(x)));
    y    = h .* x + n;
end
