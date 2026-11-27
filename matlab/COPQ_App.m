function fig = COPQ_App()
%COPQ_APP  Open the COPQ questionnaire in a MATLAB window, linked to MATLAB.
%   (To open it as a website in the browser use COPQ_Website.)
%
%   How it works
%   1. Type  COPQ_App  in the Command Window. The interface (web/index.html)
%      opens in a MATLAB window.
%   2. The user reads the 17 costs and answers the questionnaire
%      (272 questions, average ratings 0-4).
%   3. When the user presses "Compute results", the answers are sent to
%      MATLAB as a 17 x 17 matrix Z.
%   4. MATLAB runs the DEMATEL steps (dematel_analysis.m) and the
%      recommendations (copq_recommendations.m), prints every step in the
%      Command Window, puts the matrices in the Workspace and sends the
%      results back to the interface.
%
%   Variables created in the Workspace after each analysis:
%     Z, s, X, T, D, R, D_plus_R, D_minus_R, COPQ_result, COPQ_recommendations
%
%   Requires MATLAB R2019b or newer.

here = fileparts(mfilename('fullpath'));
addpath(here);
htmlFile = fullfile(here, 'web', 'index.html');
if ~isfile(htmlFile)
    error('COPQ_App:html', 'Cannot find %s', htmlFile);
end

fig = uifigure('Name', 'Quality Compass - COPQ', ...
               'Position', [60 60 1360 860]);
g = uigridlayout(fig, [1 1]);
g.Padding = [0 0 0 0];
h = uihtml(g);
h.HTMLSource = htmlFile;
h.DataChangedFcn = @(src, evt) on_message(src, here);

fprintf('\nCOPQ interface opened (MATLAB R%s).\n', version('-release'));
fprintf('Answer the questionnaire in the window and press "Compute results".\n');
fprintf('Every analysis will be printed here step by step.\n\n');
end

% -------------------------------------------------------------------------
function on_message(h, here)
msg = h.Data;
if isempty(msg) || ~(ischar(msg) || isstring(msg)), return; end
try
    req = jsondecode(char(msg));
catch
    return;
end
if ~isfield(req, 'type') || ~strcmp(req.type, 'request'), return; end
id = 0;
if isfield(req, 'id'), id = req.id; end
try
    payload = copq_handle_request(req, here);
catch err
    payload = jsonencode(struct('ok', false, 'error', err.message));
    fprintf(2, 'COPQ error: %s\n', err.message);
end
h.Data = jsonencode(struct('type', 'response', 'id', id, 'payload', payload));
end
