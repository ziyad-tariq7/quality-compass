function copq_export_results(res, C, rec, folder)
%COPQ_EXPORT_RESULTS  Save all result tables as CSV files in folder.
if nargin < 4, folder = 'results'; end
if ~exist(folder, 'dir'), mkdir(folder); end
codes = C.codes;
write_matrix(fullfile(folder, 'Z_average_direct_relation.csv'), res.Z, codes);
write_matrix(fullfile(folder, 'X_normalized.csv'), res.X, codes);
write_matrix(fullfile(folder, 'T_total_relation.csv'), res.T, codes);

fid = fopen(fullfile(folder, 'D_R_prominence_relation.csv'), 'w');
fprintf(fid, 'Code,Cause,D,R,D+R,D-R,RankDplusR,Group,Quadrant,Weight\n');
for i = 1:res.n
    fprintf(fid, '%s,"%s",%.6f,%.6f,%.6f,%.6f,%d,%s,"%s",%.6f\n', codes{i}, C.names{i}, ...
        res.D(i), res.R(i), res.P(i), res.E(i), res.rankP(i), res.group{i}, res.quadrant{i}, res.weights(i));
end
fclose(fid);

fid = fopen(fullfile(folder, 'focus_list.csv'), 'w');
fprintf(fid, 'Priority,Code,Cause,Tier,D-R,D+R,Drives,Actions\n');
for p = 1:numel(rec)
    r = rec(p);
    fprintf(fid, '%d,%s,"%s","%s",%.6f,%.6f,"%s","%s"\n', r.priority, r.code, r.name, r.tierName, ...
        r.E, r.P, strjoin(r.drives, ' '), r.actions);
end
fclose(fid);

fid = fopen(fullfile(folder, 'strongest_relations.csv'), 'w');
fprintf(fid, 'Rank,From,To,t_ij\n');
for k = 1:size(res.top, 1)
    fprintf(fid, '%d,%s,%s,%.6f\n', k, codes{res.top(k,1)}, codes{res.top(k,2)}, res.top(k,3));
end
fclose(fid);
end

function write_matrix(file, M, codes)
fid = fopen(file, 'w');
fprintf(fid, 'From\\To');
fprintf(fid, ',%s', codes{:});
fprintf(fid, '\n');
for i = 1:size(M, 1)
    fprintf(fid, '%s', codes{i});
    fprintf(fid, ',%.6f', M(i, :));
    fprintf(fid, '\n');
end
fclose(fid);
end
