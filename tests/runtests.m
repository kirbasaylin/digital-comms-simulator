function runtests()
%RUNTESTS  Self-checking test suite for the digital comms simulator.
%   Run with:  octave --quiet tests/runtests.m     (or call runtests in MATLAB)
%   Exits with a non-zero status on failure, so it can gate CI.

    addpath(fullfile(fileparts(mfilename('fullpath')), '..', 'src'));
    fprintf('Running digital-comms-simulator tests\n');
    fprintf('=====================================\n');

    nFail = 0;
    nFail = nFail + check('noiseless round-trip BPSK', @roundtrip, 2);
    nFail = nFail + check('noiseless round-trip QPSK', @roundtrip, 4);
    nFail = nFail + check('noiseless round-trip 16-QAM', @roundtrip, 16);
    nFail = nFail + check('noiseless round-trip 64-QAM', @roundtrip, 64);
    nFail = nFail + check('unit average energy', @unitEnergy, 16);
    nFail = nFail + check('Gray neighbours differ by 1 bit', @grayProperty, 16);
    nFail = nFail + check('Gray neighbours differ by 1 bit (64)', @grayProperty, 64);
    nFail = nFail + check('RRC unit energy & Nyquist', @rrcNyquist, []);
    nFail = nFail + check('BER vs theory AWGN BPSK', @() berClose(2,  'awgn'), []);
    nFail = nFail + check('BER vs theory AWGN QPSK', @() berClose(4,  'awgn'), []);
    nFail = nFail + check('BER vs theory AWGN 16-QAM', @() berClose(16, 'awgn'), []);
    nFail = nFail + check('BER vs theory RRC link (QPSK)', @berRRC, []);
    nFail = nFail + check('BER vs theory Rayleigh BPSK', @() berClose(2, 'rayleigh'), []);

    fprintf('=====================================\n');
    if nFail == 0
        fprintf('ALL TESTS PASSED\n');
    else
        fprintf('%d TEST(S) FAILED\n', nFail);
        if exist('OCTAVE_VERSION', 'builtin'); exit(1); else; error('tests failed'); end
    end
end

% ---- harness ----------------------------------------------------------
function failed = check(name, fn, arg)
    try
        if isempty(arg), fn(); else, fn(arg); end
        fprintf('  [PASS] %s\n', name);
        failed = 0;
    catch err
        fprintf('  [FAIL] %s  --  %s\n', name, err.message);
        failed = 1;
    end
end

% ---- individual tests -------------------------------------------------
function roundtrip(M)
    k = log2(M);
    b = randi([0 1], k * 5000, 1);
    assert(isequal(demodulate(modulate(b, M), M), b), 'bits not recovered');
end

function unitEnergy(M)
    [C, ~] = grayMap(M);
    assert(abs(mean(abs(C).^2) - 1) < 1e-12, 'constellation not unit energy');
end

function grayProperty(M)
    [C, k] = grayMap(M);
    for a = 1:M
        d = abs(C - C(a)); d(a) = inf;
        nb = find(abs(d - min(d)) < 1e-9);          % nearest neighbour(s)
        la = bitget(a - 1, k:-1:1);
        for j = nb.'
            lb = bitget(j - 1, k:-1:1);
            assert(sum(la ~= lb) == 1, 'neighbour differs by >1 bit');
        end
    end
end

function rrcNyquist(~)
    sps = 4; span = 8; beta = 0.25;
    h = rrcosine(beta, span, sps);
    assert(abs(sum(h.^2) - 1) < 1e-9, 'RRC not unit energy');
    rc = conv(h, h);                                % raised cosine
    c  = (numel(rc) + 1) / 2;                        % centre tap
    samples = rc(c + sps : sps : end);              % at non-zero symbol offsets
    assert(max(abs(samples)) < 5e-3, 'raised cosine not Nyquist (ISI present)');
end

function berClose(M, ch)
    if strcmp(ch, 'rayleigh'); eb = 5:5:20; else; eb = 2:2:8; end
    sim = simulateBER(M, eb, 'channel', ch, 'targetErrors', 500, 'maxBits', 8e6);
    th  = theoryBER(M, eb, ch);
    r   = sim ./ th;
    assert(all(r > 0.6 & r < 1.6), ...
        sprintf('BER off theory (ratios %s)', mat2str(round(r*100)/100)));
end

function berRRC(~)
    eb  = 2:2:8;
    sim = simulateBER(4, eb, 'pulseShape', true, 'targetErrors', 500, 'maxBits', 8e6);
    th  = theoryBER(4, eb, 'awgn');
    r   = sim ./ th;
    assert(all(r > 0.6 & r < 1.6), ...
        sprintf('RRC link off theory (ratios %s)', mat2str(round(r*100)/100)));
end
