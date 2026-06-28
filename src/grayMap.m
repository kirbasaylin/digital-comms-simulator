function [C, k] = grayMap(M)
%GRAYMAP  Gray-coded, unit-average-energy constellation for BPSK/QPSK/M-QAM.
%   [C, k] = GRAYMAP(M) returns the M-point complex constellation C (column
%   vector) and the number of bits per symbol k = log2(M). The point C(idx+1)
%   carries the k-bit label whose integer value is idx, with the labels laid
%   out so that nearest neighbours differ in exactly one bit (Gray coding).
%   C is normalised to unit average energy: mean(|C|^2) = 1.
%
%   Supported:  M = 2 (BPSK), 4 (QPSK), and square M-QAM (16, 64, 256, ...).
%   Built from first principles -- no Communications Toolbox.
%
%   Labelling convention: the top k/2 bits select the in-phase (I) level and
%   the bottom k/2 bits select the quadrature (Q) level; each axis is an
%   independent Gray-coded PAM. BPSK and QPSK fall out as special cases.

    k = log2(M);
    if mod(k, 1) ~= 0
        error('grayMap:M', 'M must be a power of two.');
    end

    if M == 2
        % BPSK: label 0 -> +1, label 1 -> -1
        C = [1; -1];
        return;
    end

    if mod(k, 2) ~= 0
        error('grayMap:square', ...
            'Only square QAM (k even) and BPSK are supported (got M=%d).', M);
    end

    L   = sqrt(M);          % levels per axis
    bpa = k / 2;            % bits per axis

    % Natural PAM amplitudes for indices 0..L-1: {-(L-1), ..., -1, 1, ..., (L-1)}
    natIdx = 0:(L - 1);
    amp    = 2 * natIdx - (L - 1);

    % Gray-ordered axis levels: input value v (a bpa-bit group) maps to the
    % amplitude whose natural index is gray2bin(v), so neighbouring values
    % differ by one bit.
    axisLevel = zeros(1, L);
    for v = 0:(L - 1)
        axisLevel(v + 1) = amp(gray2bin(v) + 1);
    end

    % Assemble the square grid. Top bpa bits -> I, bottom bpa bits -> Q.
    C = zeros(M, 1);
    for idx = 0:(M - 1)
        iBits = floor(idx / L);     % most-significant half
        qBits = mod(idx, L);        % least-significant half
        C(idx + 1) = axisLevel(iBits + 1) + 1j * axisLevel(qBits + 1);
    end

    % Normalise to unit average energy.
    C = C / sqrt(mean(abs(C).^2));
end
