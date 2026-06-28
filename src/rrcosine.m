function h = rrcosine(beta, span, sps)
%RRCOSINE  Root-raised-cosine pulse-shaping filter taps (unit energy).
%   h = RRCOSINE(beta, span, sps) returns the impulse response of a root-
%   raised-cosine filter with roll-off BETA in [0,1], truncated to SPAN
%   symbol periods, at SPS samples per symbol. The result has span*sps+1
%   taps and is normalised to unit energy (sum(h.^2) = 1), so a matched
%   TX/RX pair forms a Nyquist (zero-ISI) raised-cosine response with unit
%   gain at the symbol-sampling instants.
%
%   Closed-form impulse response (Proakis), with the removable singularities
%   at t = 0 and |4*beta*t| = 1 handled explicitly. No toolbox required.

    N = span * sps;
    t = (-N/2 : N/2) / sps;            % time axis in symbol durations
    h = zeros(size(t));

    for i = 1:numel(t)
        ti = t(i);
        if abs(ti) < 1e-12
            % t = 0
            h(i) = 1 - beta + 4 * beta / pi;
        elseif beta > 0 && abs(abs(4 * beta * ti) - 1) < 1e-10
            % t = +/- 1/(4*beta): L'Hopital limit
            h(i) = (beta / sqrt(2)) * ...
                   ((1 + 2/pi) * sin(pi / (4 * beta)) + ...
                    (1 - 2/pi) * cos(pi / (4 * beta)));
        else
            num  = sin(pi * ti * (1 - beta)) + ...
                   4 * beta * ti .* cos(pi * ti * (1 + beta));
            den  = pi * ti .* (1 - (4 * beta * ti).^2);
            h(i) = num / den;
        end
    end

    h = h / sqrt(sum(h.^2));           % unit energy
end
