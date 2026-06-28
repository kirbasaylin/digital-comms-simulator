% CONSTELLATION_DEMO  Transmitted vs received 16-QAM constellation through
%                     AWGN, illustrating the decision clusters Gray coding
%                     protects.

addpath(fullfile(fileparts(mfilename('fullpath')), '..', 'src'));
if exist('OCTAVE_VERSION', 'builtin'); graphics_toolkit('gnuplot'); end

M       = 16;
ebn0_db = 18;
k       = log2(M);

bits = randi([0 1], k * 4000, 1);
[tx, C] = modulate(bits, M);
rx      = awgnChannel(tx, ebn0_db, k);

fig = figure('visible', 'off', 'position', [100 100 620 600]);
hold on;
plot(real(rx), imag(rx), '.', 'color', [0.2 0.5 0.85], 'markersize', 4);
plot(real(C),  imag(C),  'kx', 'markersize', 11, 'linewidth', 2);

grid on; box on; axis equal;
lim = 1.6;
axis([-lim lim -lim lim]);
xlabel('In-phase');
ylabel('Quadrature');
title(sprintf('16-QAM at Eb/N0 = %d dB  (x = ideal points)', ebn0_db));

outdir = fullfile(fileparts(mfilename('fullpath')), '..', 'docs', 'figures');
print(fig, fullfile(outdir, 'constellation.png'), '-dpng', '-r130');
close(fig);
fprintf('saved docs/figures/constellation.png\n');
