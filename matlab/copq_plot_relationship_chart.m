function fig = copq_plot_relationship_chart(res, C, titleStr)
%COPQ_PLOT_RELATIONSHIP_CHART  Cause and effect relationship chart (Figure 2.2).
%   Plots every cause at (D + R, D - R). The horizontal axis separates the
%   cause group (above) from the effect group (below); the dashed line at
%   the mean prominence splits high and low prominence (four quadrants).
if nargin < 2, C = copq_causes(); end
if nargin < 3, titleStr = 'Cause and effect relationship chart (D + R vs D - R)'; end

fig = figure('Name', 'COPQ relationship chart', 'Color', 'w');
hold on; box on; grid on;
P = res.P; E = res.E;
xl = [floor(min(P)*2)/2 - 0.25, ceil(max(P)*2)/2 + 0.25];
yl = [floor(min(E)*2)/2 - 0.25, ceil(max(E)*2)/2 + 0.25];

plot(xl, [0 0], 'k-', 'LineWidth', 1);
plot([res.meanP res.meanP], yl, 'k--', 'LineWidth', 1);

cCause  = [0.15 0.40 0.75];
cEffect = [0.85 0.40 0.10];
cBal    = [0.45 0.45 0.45];
for i = 1:res.n
    switch res.group{i}
        case 'Cause',  c = cCause;
        case 'Effect', c = cEffect;
        otherwise,     c = cBal;
    end
    plot(P(i), E(i), 'o', 'MarkerSize', 9, 'MarkerFaceColor', c, 'MarkerEdgeColor', 'k');
    text(P(i) + 0.05, E(i) + 0.07, C.codes{i}, 'FontWeight', 'bold', 'FontSize', 10);
end
text(xl(2) - 0.05, yl(2) - 0.1, 'I  core causes',        'HorizontalAlignment', 'right', 'Color', cCause);
text(xl(1) + 0.05, yl(2) - 0.1, 'II  driving causes',    'HorizontalAlignment', 'left',  'Color', cCause);
text(xl(1) + 0.05, yl(1) + 0.1, 'III  independent effects','HorizontalAlignment','left', 'Color', cEffect);
text(xl(2) - 0.05, yl(1) + 0.1, 'IV  core effects',      'HorizontalAlignment', 'right', 'Color', cEffect);
xlim(xl); ylim(yl);
xlabel('Prominence  D + R');
ylabel('Relation  D - R');
title(titleStr);
text(res.meanP, yl(2), sprintf(' mean = %.3f', res.meanP), 'VerticalAlignment', 'top', 'FontSize', 8);
hold off;
end
