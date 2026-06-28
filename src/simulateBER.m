function [ber, nBits, nErr] = simulateBER(M, ebn0_db, varargin)
%SIMULATEBER  Monte-Carlo bit-error rate for the digital link.
%   ber = SIMULATEBER(M, ebn0_db) runs a Gray-coded link at each Eb/N0 point
%   (a vector, in dB) and returns the measured BER. Bits are accumulated at
%   each point until a target number of bit errors is observed (so high-SNR
%   points stay statistically meaningful) or a bit budget is exhausted.
%
%   [ber, nBits, nErr] = SIMULATEBER(...) also returns the bit counts and
%   error counts actually used at each point.
%
%   Name/value options:
%     'channel'      'awgn' (default) | 'rayleigh'
%     'pulseShape'   false (default) | true  -- full RRC TX/matched-RX chain
%                    (AWGN only; demonstrates the zero-ISI Nyquist property)
%     'beta'         RRC roll-off, default 0.25
%     'span'         RRC length in symbols, default 8
%     'sps'          samples per symbol, default 4
%     'targetErrors' stop after this many bit errors, default 200
%     'maxBits'      per-point bit budget, default 2e6
%     'minBits'      minimum bits per point, default 1e4
%     'seed'         RNG seed for reproducibility, default 1
%
%   Examples:
%     ber = simulateBER(16, 0:2:14);                       % 16-QAM, AWGN
%     ber = simulateBER(4, 0:2:30, 'channel','rayleigh');  % QPSK, Rayleigh
%     ber = simulateBER(4, 0:2:12, 'pulseShape', true);    % full RRC link
%
%   See also THEORYBER, MODULATE, DEMODULATE, AWGNCHANNEL, RAYLEIGHCHANNEL.

    p = parseOpts(varargin{:});
    rng_local(p.seed);

    k        = log2(M);
    nPts     = numel(ebn0_db);
    ber      = zeros(1, nPts);
    nBits    = zeros(1, nPts);
    nErr     = zeros(1, nPts);

    if p.pulseShape
        h     = rrcosine(p.beta, p.span, p.sps);
        delay = p.span * p.sps;            % total group delay of TX*RX cascade
    end

    blk = 20000;   % symbols per Monte-Carlo block

    for ii = 1:nPts
        eb    = ebn0_db(ii);
        bitsT = 0; errT = 0;

        while errT < p.targetErrors && bitsT < p.maxBits
            nbits = blk * k;
            tx    = randi([0 1], nbits, 1);
            sym   = modulate(tx, M);

            switch lower(p.channel)
                case 'awgn'
                    if p.pulseShape
                        rxSym = rrcLink(sym, h, p.sps, delay, eb, k);
                    else
                        rxSym = awgnChannel(sym, eb, k);
                    end

                case 'rayleigh'
                    [y, hf] = rayleighChannel(sym, eb, k);
                    rxSym   = y ./ hf;        % coherent, perfect-CSI equalise

                otherwise
                    error('simulateBER:channel', ...
                          'Unknown channel "%s".', p.channel);
            end

            rx    = demodulate(rxSym, M);
            errT  = errT  + sum(rx ~= tx);
            bitsT = bitsT + nbits;

            if bitsT >= p.minBits && errT >= p.targetErrors
                break;
            end
        end

        nBits(ii) = bitsT;
        nErr(ii)  = errT;
        ber(ii)   = errT / bitsT;
    end
end

% ------------------------------------------------------------------------
function rxSym = rrcLink(sym, h, sps, delay, ebn0_db, k)
%RRCLINK  Upsample -> RRC -> AWGN -> matched RRC -> downsample at peak.
    up            = zeros(numel(sym) * sps, 1);
    up(1:sps:end) = sym;                 % zero-insertion upsample
    tx            = conv(up, h);         % pulse shaping
    rxWave        = awgnChannel(tx, ebn0_db, k);
    mf            = conv(rxWave, h);     % matched filter (h real, symmetric)

    idx   = (delay + 1) + (0:numel(sym)-1) * sps;   % optimal sampling instants
    rxSym = mf(idx);
end

% ------------------------------------------------------------------------
function p = parseOpts(varargin)
    p.channel      = 'awgn';
    p.pulseShape   = false;
    p.beta         = 0.25;
    p.span         = 8;
    p.sps          = 4;
    p.targetErrors = 200;
    p.maxBits      = 2e6;
    p.minBits      = 1e4;
    p.seed         = 1;
    fn = fieldnames(p);
    for i = 1:2:numel(varargin)
        name = varargin{i};
        match = fn(strcmpi(fn, name));
        if isempty(match)
            error('simulateBER:opt', 'Unknown option "%s".', name);
        end
        p.(match{1}) = varargin{i + 1};
    end
end

% ------------------------------------------------------------------------
function rng_local(seed)
%RNG_LOCAL  Seed the RNG in a MATLAB/Octave-compatible way.
    try
        rng(seed);                       % MATLAB and recent Octave
    catch
        rand('state', seed); randn('state', seed);   %#ok<RAND>
    end
end
