function payload = copq_handle_request(req, here)
%COPQ_HANDLE_REQUEST  Process one request coming from the interface.
%   payload = copq_handle_request(req, here)
%     req  : struct (or JSON text) with fields action, Z, meta
%     here : project folder (results are saved in here/results)
%   Returns the JSON text sent back to the interface.
%
%   For action 'analyze' MATLAB:
%     1) runs the DEMATEL steps and the recommendations (copq_api)
%     2) prints every step in the Command Window
%     3) puts Z, s, X, T, D, R, D_plus_R, D_minus_R in the Workspace
%     4) saves the answers and the results in results/responses/<date>_<facility>
%        and adds one line to results/responses_log.csv

if ischar(req) || isstring(req)
    req = jsondecode(char(req));
end
if ~isfield(req, 'action'), req.action = 'analyze'; end

switch req.action
    case 'info'
        payload = copq_api(req);

    case 'analyze'
        payload = copq_api(req);
        reply = jsondecode(payload);
        if ~reply.ok
            fprintf(2, 'COPQ: request rejected - %s\n', reply.error);
            return;
        end
        C = copq_causes();
        res = dematel_analysis(double(req.Z));
        rec = copq_recommendations(res, C);
        meta = struct('org', '', 'fac', '', 'n', '');
        if isfield(req, 'meta')
            f = fieldnames(req.meta);
            for k = 1:numel(f), meta.(f{k}) = req.meta.(f{k}); end
        end
        stampD = copq_now('display');
        stampF = copq_now('file');
        fprintf('\n>>> New questionnaire received (%s)\n', stampD);
        if ~isempty(meta.org), fprintf('    Facility    : %s\n', txt(meta.org)); end
        if ~isempty(meta.fac), fprintf('    Type        : %s\n', txt(meta.fac)); end
        if ~isempty(meta.n),   fprintf('    Respondents : %s\n', txt(meta.n));   end
        copq_print_results(res, C, rec);

        assignin('base', 'Z', res.Z);
        assignin('base', 's', res.s);
        assignin('base', 'X', res.X);
        assignin('base', 'T', res.T);
        assignin('base', 'D', res.D);
        assignin('base', 'R', res.R);
        assignin('base', 'D_plus_R', res.P);
        assignin('base', 'D_minus_R', res.E);
        assignin('base', 'COPQ_result', res);
        assignin('base', 'COPQ_recommendations', rec);

        try
            save_response(res, C, rec, meta, stampD, stampF, here);
        catch err
            fprintf(2, 'COPQ: could not save the response - %s\n', err.message);
        end

    otherwise
        payload = jsonencode(struct('ok', false, 'error', 'unknown action'));
end
end

% -------------------------------------------------------------------------
function save_response(res, C, rec, meta, stampD, stampF, here)
base = fullfile(here, 'results');
if ~exist(base, 'dir'), mkdir(base); end
org = regexprep(txt(meta.org), '[^A-Za-z0-9_\-]', '');
if isempty(org), org = 'response'; end
name = [stampF '_' org];
folder = fullfile(base, 'responses', name);
copq_export_results(res, C, rec, folder);
Z = res.Z; %#ok<NASGU>
save(fullfile(folder, 'copq_analysis.mat'), 'Z', 'res', 'rec', 'meta');

logFile = fullfile(base, 'responses_log.csv');
isNew = ~exist(logFile, 'file');
fid = fopen(logFile, 'a', 'n', 'UTF-8');
if isNew
    fprintf(fid, 'Date,Facility,Type,Respondents,NetCauses,SolveFirst,RootDrivers,Folder\n');
end
t1 = {rec([rec.tier] == 1).code};
t2 = {rec([rec.tier] == 2).code};
fprintf(fid, '%s,"%s","%s","%s",%d,"%s","%s",%s\n', stampD, ...
    txt(meta.org), txt(meta.fac), txt(meta.n), ...
    sum(strcmp(res.group, 'Cause')), strjoin(t1, ' '), strjoin(t2, ' '), name);
fclose(fid);
fprintf('Response saved in results\\responses\\%s\n', name);
end

function s = txt(v)
if isnumeric(v), s = num2str(v); else, s = char(v); end
end
