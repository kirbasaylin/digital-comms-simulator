function ber = theoryBER(M, ebn0_db, channel)
%THEORYBER  Closed-form bit-error-rate reference for Gray-coded modulation.
%   ber = THEORYBER(M, ebn0_db, channel) returns the theoretical BER versus
%   Eb/N0 (in dB) used to validate the Monte-Carlo simulator. CHANNEL is
%   'awgn' (default) or 'rayleigh'.
%
%   AWGN:
%     BPSK / QPSK :  Pb = Q( sqrt(2 * Eb/N0) )
%     Square M-QAM:  Pb ~ (4/k)(1 - 1/sqrt(M)) Q( sqrt( 3k/(M-1) * Eb/N0 ) )
%                    (Gray-coded nearest-neighbour approximation, k = log2 M)
%
%   Rayleigh (coherent, perfect CSI, average Eb/N0):
%     BPSK / QPSK :  Pb = 0.5 ( 1 - sqrt( g / (1 + g) ) ),  g = Eb/N0
%     Square M-QAM:  Pb ~ (2/k)(1 - 1/sqrt(M))( 1 - sqrt( c/(1+c) ) ),
%                    c = 1.5 k (Eb/N0) / (M - 1)
%
%   See also QFUN, SIMULATEBER.

    if nargin < 3 || isempty(channel)
        channel = 'awgn';
    end

    ebn0 = 10.^(ebn0_db / 10);
    k    = log2(M);

    switch lower(channel)
        case 'awgn'
            if M == 2 || M == 4
                ber = qfun(sqrt(2 * ebn0));
            else
                ber = (4 / k) * (1 - 1/sqrt(M)) .* ...
                      qfun(sqrt(3 * k / (M - 1) .* ebn0));
            end

        case 'rayleigh'
            if M == 2 || M == 4
                ber = 0.5 * (1 - sqrt(ebn0 ./ (1 + ebn0)));
            else
                c   = 1.5 * k .* ebn0 / (M - 1);
                ber = (2 / k) * (1 - 1/sqrt(M)) .* (1 - sqrt(c ./ (1 + c)));
            end

        otherwise
            error('theoryBER:channel', 'Unknown channel "%s".', channel);
    end
end
