function COPQ_Website(port)
%COPQ_WEBSITE  Run the COPQ questionnaire as a website, analysed by MATLAB.
%
%   COPQ_Website          start the website on http://localhost:8080
%   COPQ_Website(8090)    use another port
%   Stop the website      press Ctrl+C in the Command Window
%
%   How it works (no Java, no toolbox, nothing to install):
%   - Windows PowerShell (copq_server.ps1) serves the page web/index.html.
%   - When a visitor presses "Analyse", the answers are written to a queue
%     folder. This function reads them, runs the analysis
%     (copq_handle_request -> copq_api -> dematel_analysis ->
%     copq_recommendations), prints the steps, saves the response in
%     results/responses and writes the results back for the visitor's page.
%   - The Command Window stays busy while the website is running.

if nargin < 1, port = 8080; end
here = fileparts(mfilename('fullpath'));
addpath(here);

webDir = fullfile(here, 'web');
started = false;
lastErr = '';
for p = port:port + 10
    queue = fullfile(tempdir, sprintf('copq_queue_%d', p));
    stop_old(queue);                                % stop a server left from an earlier session
    if exist(queue, 'dir'), rmdir(queue, 's'); end
    mkdir(queue);
    if ispc
        cmd = sprintf(['start "COPQ website server" /min powershell -NoProfile -ExecutionPolicy Bypass ', ...
            '-File "%s" -Port %d -Root "%s" -Queue "%s"'], fullfile(here, 'copq_server.ps1'), p, webDir, queue);
    else
        cmd = sprintf('python3 "%s" %d "%s" "%s" > /dev/null 2>&1 &', ...
            fullfile(here, 'copq_server.py'), p, webDir, queue);
    end
    system(cmd);
    pidFile = fullfile(queue, 'server.pid');
    errFile = fullfile(queue, 'server.err');
    t0 = tic;
    while ~exist(pidFile, 'file') && ~exist(errFile, 'file') && toc(t0) < 15
        pause(0.2);
    end
    if exist(pidFile, 'file')
        port = p; started = true;
        break;
    end
    if exist(errFile, 'file')
        lastErr = strtrim(fileread(errFile));
        fprintf('Port %d is busy, trying %d...\n', p, p + 1);
    else
        lastErr = 'the server process did not start';
    end
end
if ~started
    error('COPQ_Website:server', 'The web server could not start (%s). Use COPQ_App instead.', lastErr);
end
cleaner = onCleanup(@() stop_server(queue)); %#ok<NASGU>

url = sprintf('http://localhost:%d', port);
fprintf('\n=====================================================\n');
fprintf(' Quality Compass website is running:  %s\n', url);
fprintf(' To stop it: click in the Command Window and press Ctrl+C\n');
fprintf('=====================================================\n');
fprintf('Waiting for questionnaires... each analysis will be printed here.\n\n');
open_browser(url);

% ---- serve requests ----
while true
    reqs = dir(fullfile(queue, 'req_*.json'));
    for k = 1:numel(reqs)
        inFile = fullfile(queue, reqs(k).name);
        id = reqs(k).name(5:end-5);
        try
            fid = fopen(inFile, 'r');
            raw = fread(fid, Inf, '*uint8')';
            fclose(fid);
            delete(inFile);
            payload = copq_handle_request(native2unicode(raw, 'UTF-8'), here);
        catch err
            payload = jsonencode(struct('ok', false, 'error', err.message));
            fprintf(2, 'COPQ error: %s\n', err.message);
        end
        tmp = fullfile(queue, ['res_' id '.tmp']);
        fid = fopen(tmp, 'w');
        fwrite(fid, unicode2native(payload, 'UTF-8'));
        fclose(fid);
        movefile(tmp, fullfile(queue, ['res_' id '.json']));
    end
    pause(0.2);
end
end

% -------------------------------------------------------------------------
function stop_old(queue)
pidFile = fullfile(queue, 'server.pid');
if exist(pidFile, 'file')
    pid = strtrim(fileread(pidFile));
    if ispc
        system(['taskkill /PID ' pid ' /F > NUL 2>&1']);
    else
        system(['kill ' pid ' > /dev/null 2>&1']);
    end
    pause(0.5);
end
end

function stop_server(queue)
pidFile = fullfile(queue, 'server.pid');
if exist(pidFile, 'file')
    pid = strtrim(fileread(pidFile));
    if ispc
        system(['taskkill /PID ' pid ' /F > NUL 2>&1']);
    else
        system(['kill ' pid ' > /dev/null 2>&1']);
    end
end
fprintf('\nCOPQ website stopped.\n');
end

function open_browser(url)
if ispc
    system(['start "" "' url '"']);
elseif ismac
    system(['open "' url '"']);
else
    system(['xdg-open "' url '" > /dev/null 2>&1 &']);
end
end
