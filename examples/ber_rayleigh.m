% BER_RAYLEIGH  The diversity penalty of flat fading: QPSK and 16-QAM over
%               AWGN vs coherent Rayleigh (perfect CSI), with theory overlays.

addpath(fullfile(fileparts(mfilename('fullpath')), '..', 'src'));
if exist('OCTAVE_VERSION', 'builtin'); graphics_toolkit('gnuplot'); end

ebFine = 0:0.5:30;

fig = figure('visible', 'off', 'position', [100 100 760 560]);
hold on;

cfg = { 4, 'awgn',     'QPSK  AWGN',     [0 0.45 0.74], 0:2:14;
        4, 'rayleigh', 'QPSK  Rayleigh', [0.30 0.55 0.95], 0:3:30;
       16, 'awgn',     '16-QAM AWGN',    [0.85 0.33 0.10], 0:2:18;
       16, 'rayleigh', '16-QAM Rayleigh',[0.95 0.55 0.25], 0:3:30 };

for i = 1:size(cfg, 1)
    M    = cfg{i, 1};  ch = cfg{i, 2};  name = cfg{i, 3};
    col  = cfg{i, 4};  ebMC = cfg{i, 5};

    sim = simulateBER(M, ebMC, 'channel', ch, 'targetErrors', 400, 'maxBits', 6e6);
    th  = theoryBER(M, ebFine, ch);

    semilogy(ebFine, th, '-',  'color', col, 'linewidth', 1.6, ...
             'handlevisibility', 'off');
    semilogy(ebMC,   sim, 'o', 'color', col, 'markersize', 6, ...
             'markerfacecolor', col, 'displayname', name);
    fprintf('%-16s done\n', name);
end

grid on; box on;
set(gca, 'yscale', 'log', 'ygrid', 'on', 'xminorgrid', 'on');
axis([0 30 1e-5 1]);
xlabel('Eb/N0 (dB)');
ylabel('Bit error rate');
title('AWGN vs flat Rayleigh fading (perfect CSI)');
legend('location', 'southwest');

outdir = fullfile(fileparts(mfilename('fullpath')), '..', 'docs', 'figures');
print(fig, fullfile(outdir, 'ber_rayleigh.png'), '-dpng', '-r130');
close(fig);
fprintf('saved docs/figures/ber_rayleigh.png\n');
