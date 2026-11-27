function fig = copq_plot_impact_map(res, C, topN)
%COPQ_PLOT_IMPACT_MAP  Impact-relation map of the strongest relations (Figure 2.3).
%   Nodes sit at (D + R, D - R); arrows show the topN strongest t_ij,
%   line width proportional to t_ij.
if nargin < 2, C = copq_causes(); end
if nargin < 3, topN = 20; end
topN = min(topN, size(res.top, 1));

fig = figure('Name', 'COPQ impact-relation map', 'Color', 'w');
hold on; box on; grid on;
P = res.P; E = res.E;
tmax = res.top(1, 3); tmin = res.top(topN, 3);
for k = 1:topN
    i = res.top(k, 1); j = res.top(k, 2); t = res.top(k, 3);
    w = 0.8 + 3.2 * (t - tmin) / max(tmax - tmin, eps);
    x1 = P(i); y1 = E(i); x2 = P(j); y2 = E(j);
    % shorten the arrow so it stops at the node edge
    dx = x2 - x1; dy = y2 - y1; L = hypot(dx, dy);
    ux = dx / L; uy = dy / L;
    xs = x1 + 0.08*ux; ys = y1 + 0.08*uy;
    xe = x2 - 0.10*ux; ye = y2 - 0.10*uy;
    plot([xs xe], [ys ye], '-', 'Color', [0.2 0.2 0.2 ], 'LineWidth', w);
    % arrow head
    h = 0.09; b = 0.045;
    px = [xe, xe - h*ux + b*uy, xe - h*ux - b*uy];
    py = [ye, ye - h*uy - b*ux, ye - h*uy + b*ux];
    patch(px, py, [0.2 0.2 0.2], 'EdgeColor', 'none');
end
for i = 1:res.n
    if strcmp(res.group{i}, 'Cause'), c = [0.15 0.40 0.75];
    elseif strcmp(res.group{i}, 'Effect'), c = [0.85 0.40 0.10];
    else, c = [0.45 0.45 0.45]; end
    plot(P(i), E(i), 'o', 'MarkerSize', 12, 'MarkerFaceColor', c, 'MarkerEdgeColor', 'k');
    text(P(i) + 0.07, E(i) + 0.09, C.codes{i}, 'FontWeight', 'bold');
end
plot(xlim, [0 0], 'k-');
plot([res.meanP res.meanP], ylim, 'k--');
xlabel('Prominence  D + R'); ylabel('Relation  D - R');
title(sprintf('Impact-relation map of the %d strongest relations', topN));
hold off;
end
