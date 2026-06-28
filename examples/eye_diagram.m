% EYE_DIAGRAM  Eye diagram of an RRC-shaped QPSK waveform (in-phase rail).
%              A wide-open eye at the sampling instant is the time-domain
%              signature of the zero-ISI Nyquist pulse.

addpath(fullfile(fileparts(mfilename('fullpath')), '..', 'src'));
if exist('OCTAVE_VERSION', 'builtin'); graphics_toolkit('gnuplot'); end

M    = 4;
sps  = 8;          % oversampling for a smooth trace
beta = 0.25;
span = 8;
k    = log2(M);

bits = randi([0 1], k * 500, 1);
sym  = modulate(bits, M);
h    = rrcosine(beta, span, sps);

up            = zeros(numel(sym) * sps, 1);
up(1:sps:end) = sym;
tx            = conv(up, h);
mf            = conv(tx, h);            % matched-filtered (raised-cosine) shape

% Trim filter transients and align to symbol centres.
delay = span * sps;
y     = real(mf(delay + 1 : end - delay));

% Overlay successive 2-symbol windows.
win = 2 * sps;
nTr = floor(numel(y) / win) - 1;
t   = (0:win) / sps;

fig = figure('visible', 'off', 'position', [100 100 720 520]);
hold on;
for n = 1:nTr
    seg = y((n-1)*win + 1 : (n-1)*win + win + 1);
    plot(t, seg, '-', 'color', [0.6 0.74 0.9]);
end
xline_at = 1;     % sampling instant (symbol centre) in this window
plot([xline_at xline_at], ylim, 'k--', 'linewidth', 1);

grid on; box on;
xlabel('Time (symbol periods)');
ylabel('In-phase amplitude');
title('Eye diagram: RRC-shaped QPSK (matched-filtered)');

outdir = fullfile(fileparts(mfilename('fullpath')), '..', 'docs', 'figures');
print(fig, fullfile(outdir, 'eye_diagram.png'), '-dpng', '-r130');
close(fig);
fprintf('saved docs/figures/eye_diagram.png\n');
