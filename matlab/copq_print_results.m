function copq_print_results(res, C, rec)
%COPQ_PRINT_RESULTS  Print every solution step of DEMATEL in the Command Window.
%   copq_print_results(res, C, rec)
%     res : output of dematel_analysis
%     C   : copq_causes()
%     rec : output of copq_recommendations
if nargin < 2, C = copq_causes(); end
if nargin < 3, rec = copq_recommendations(res, C); end
codes = C.codes;
line = repmat('=', 1, 78);

fprintf('\n%s\n STEP 1 - Average direct-relation matrix Z (answers of the questionnaire)\n%s\n', line, line);
fprintf(' Rows influence columns, scale 0 (no influence) to 4 (very high).\n');
copq_print_matrix(res.Z, codes, 'Z =', '%7.2f');

fprintf('\n%s\n STEP 2 - Normalization factor s\n%s\n', line, line);
[~, iR] = max(res.rowSumZ); [~, iC] = max(res.colSumZ);
fprintf(' Largest row sum of Z    = %.3f  (%s)\n', res.rowSumZ(iR), codes{iR});
fprintf(' Largest column sum of Z = %.3f  (%s)\n', res.colSumZ(iC), codes{iC});
fprintf(' s = max(%.3f, %.3f) = %.3f\n', res.rowSumZ(iR), res.colSumZ(iC), res.s);

fprintf('\n%s\n STEP 3 - Normalized direct-relation matrix  X = Z / s\n%s\n', line, line);
copq_print_matrix(res.X, codes, 'X =');
fprintf(' Largest row sum of X = %.3f, largest column sum = %.3f  (<= 1, so I - X is invertible)\n', ...
    max(res.rowSumX), max(res.colSumX));

fprintf('\n%s\n STEP 4 - Total-relation matrix  T = X (I - X)^-1\n%s\n', line, line);
copq_print_matrix(res.T, codes, 'T =');
fprintf(' Mean of T = %.3f, SD of T = %.3f\n', res.meanT, res.sdT);

fprintf('\n%s\n STEP 5 - D (row sums of T), R (column sums), D+R and D-R\n%s\n', line, line);
fprintf(' %-5s %-34s %7s %7s %7s %8s %5s  %-9s %s\n', 'Code', 'Cost', 'D', 'R', 'D+R', 'D-R', 'Rank', 'Group', 'Quadrant');
for i = 1:res.n
    fprintf(' %-5s %-34s %7.3f %7.3f %7.3f %+8.3f %5d  %-9s %s\n', codes{i}, C.names{i}, ...
        res.D(i), res.R(i), res.P(i), res.E(i), res.rankP(i), res.group{i}, res.quadrant{i});
end
fprintf(' Mean prominence (D+R) = %.3f\n', res.meanP);
fprintf(' D-R > 0 : net CAUSE  |  D-R < 0 : net EFFECT  |  |D-R| < %.2f : BALANCED\n', res.opts.balancedTol);

fprintf('\n%s\n STEP 6 - Significant relations\n%s\n', line, line);
fprintf(' Threshold = mean(T) = %.3f  -> %d of %d relations\n', res.alpha1, res.nSig1, res.n*(res.n-1));
fprintf(' Threshold = mean + SD = %.3f -> %d relations\n', res.alpha2, res.nSig2);
fprintf(' Strongest relations:\n');
for k = 1:min(10, size(res.top, 1))
    i = res.top(k, 1); j = res.top(k, 2);
    fprintf('  %2d. %-4s -> %-4s  t = %.3f\n', k, codes{i}, codes{j}, res.top(k, 3));
end

fprintf('\n%s\n STEP 7 - RECOMMENDATIONS: which costs to focus on\n%s\n', line, line);
for p = 1:numel(rec)
    r = rec(p);
    fprintf(' %2d. %-4s %-34s %-40s D-R=%+.3f  D+R=%.3f\n', r.priority, r.code, r.name, r.tierName, r.E, r.P);
    if r.tier <= 2
        fprintf('       fixing it reduces: %s\n', strjoin(r.drives, ', '));
        fprintf('       actions: %s\n', r.actions);
    end
end
fprintf('%s\n', line);
end
