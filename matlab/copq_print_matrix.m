function copq_print_matrix(M, codes, titleStr, fmt)
%COPQ_PRINT_MATRIX  Print a labelled n x n matrix to the Command Window.
if nargin < 4, fmt = '%7.3f'; end
fprintf('\n%s\n', titleStr);
fprintf('%-5s', 'From');
fprintf('%7s', codes{:});
fprintf('\n');
for i = 1:size(M, 1)
    fprintf('%-5s', codes{i});
    fprintf(fmt, M(i, :));
    fprintf('\n');
end
end
