% BER_AWGN  Monte-Carlo BER vs Eb/N0 over AWGN for BPSK/QPSK/16-QAM/64-QAM,
%           overlaid on the closed-form theory curves.
%
% Run from anywhere; it locates the src/ folder relative to this file.

addpath(fullfile(fileparts(mfilename('fullpath')), '..', 'src'));
if exist('OCTAVE_VERSION', 'builtin'); graphics_toolkit('gnuplot'); end

schemes = {2, 'BPSK';  4, 'QPSK';  16, '16-QAM';  64, '64-QAM'};
ebFine  = 0:0.5:20;                 % smooth theory axis
colors  = {[0 0.45 0.74], [0.85 0.33 0.10], [0.47 0.67 0.19], [0.49 0.18 0.56]};

fig = figure('visible', 'off', 'position', [100 100 760 560]);
hold on;

for s = 1:size(schemes, 1)
    M    = schemes{s, 1};
    name = schemes{s, 2};
    ebMC = 0:2:ceil(ebFine(end));
    if M >= 16, ebMC = 0:2:20; end

    sim = simulateBER(M, ebMC, 'targetErrors', 400, 'maxBits', 6e6);
    th  = theoryBER(M, ebFine, 'awgn');

    semilogy(ebFine, th, '-',  'color', colors{s}, 'linewidth', 1.6, ...
             'handlevisibility', 'off');
    semilogy(ebMC,   sim, 'o', 'color', colors{s}, 'markersize', 6, ...
             'markerfacecolor', colors{s}, 'displayname', name);
    fprintf('%-7s done\n', name);
end

grid on; box on;
set(gca, 'yscale', 'log', 'ygrid', 'on', 'xminorgrid', 'on');
axis([0 20 1e-6 1]);
xlabel('Eb/N0 (dB)');
ylabel('Bit error rate');
title('AWGN: Monte-Carlo (markers) vs theory (lines)');
legend('location', 'southwest');

outdir = fullfile(fileparts(mfilename('fullpath')), '..', 'docs', 'figures');
print(fig, fullfile(outdir, 'ber_awgn.png'), '-dpng', '-r130');
close(fig);
fprintf('saved docs/figures/ber_awgn.png\n');
