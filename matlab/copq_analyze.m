function [res, rec] = copq_analyze(input)
%COPQ_ANALYZE  Run the DEMATEL solution steps from the Command Window.
%   [res, rec] = copq_analyze(Z)       Z  : 17 x 17 average matrix (0-4)
%   [res, rec] = copq_analyze(A)       A  : 17 x 17 x H answers of H people
%                                         (averaged first: z = (1/H) sum a(k))
%   [res, rec] = copq_analyze('f.csv') CSV with 17 rows of 17 values
%                                         (the file saved by the interface works)
%
%   Order of rows/columns: DT CF OC SD LR ID IR WT PIT ST IC ME HAI SB EI CS UW
%   Rows influence columns, diagonal = 0.

C = copq_causes();
if ischar(input) || isstring(input)
    Z = read_matrix_csv(char(input), C.n);
elseif ndims(input) == 3
    A = double(input);
    fprintf('Respondents: %d -> averaging (Stage 3)\n', size(A, 3));
    Z = copq_aggregate(A);
    if size(A, 3) > 2
        fprintf('Consensus gap = %.2f %%   Kendall''s W = %.3f\n', consensus_gap(A), kendall_w(A));
    end
else
    Z = double(input);
end

res = dematel_analysis(Z);
rec = copq_recommendations(res, C);
copq_print_results(res, C, rec);
copq_plot_relationship_chart(res, C);
copq_plot_impact_map(res, C, 20);
end

function Z = read_matrix_csv(file, n)
txt = fileread(file);
lines = regexp(txt, '\r?\n', 'split');
rows = {};
for i = 1:numel(lines)
    parts = strsplit(strtrim(lines{i}), {',', ';', sprintf('\t')});
    vals = str2double(parts);
    vals = vals(~isnan(vals));
    if numel(vals) == n
        rows{end+1} = vals; %#ok<AGROW>
    end
end
if numel(rows) ~= n
    error('copq_analyze:csv', 'Expected %d rows of %d numbers in %s.', n, n, file);
end
Z = vertcat(rows{:});
end
