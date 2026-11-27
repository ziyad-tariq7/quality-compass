function out = copq_api(in)
%COPQ_API  Single entry point used by the web interface.
%   jsonOut = copq_api(jsonIn) receives a JSON request (char) or a struct
%   and returns a JSON string. It is called by:
%     - COPQ_App.m      (MATLAB desktop app, uihtml bridge)
%     - server/server.py (web server through the MATLAB Engine for Python)
%
%   Request fields
%     action : 'analyze'   -> run DEMATEL on the matrix Z sent by the user
%              'info'      -> engine/version information only
%     Z      : 17 x 17 average direct-relation matrix (rows influence columns)
%
%   Computation: dematel_analysis -> copq_recommendations.

try
    if ischar(in) || isstring(in)
        req = jsondecode(char(in));
    else
        req = in;
    end
    if ~isfield(req, 'action'), req.action = 'analyze'; end

    C = copq_causes();
    resp = struct();
    resp.ok = true;
    resp.engine = engine_name();
    resp.action = req.action;
    resp.codes = C.codes;
    resp.names = C.names;

    switch lower(req.action)
        case 'info'
            % nothing else
        case 'analyze'
            if ~isfield(req, 'Z')
                error('copq_api:noZ', 'The request has no matrix Z.');
            end
            Z = double(req.Z);
            validate_matrix(Z, C.n);
            resp.result = pack_result(dematel_analysis(Z), C);
        otherwise
            error('copq_api:action', 'Unknown action "%s".', req.action);
    end
    out = jsonencode(resp);
catch err
    e.ok = false;
    e.engine = engine_name();
    e.error = err.message;
    out = jsonencode(e);
end
end

% -------------------------------------------------------------------------
function validate_matrix(Z, n)
if ~isequal(size(Z), [n n])
    error('copq_api:size', 'Z must be %d x %d (received %d x %d).', n, n, size(Z, 1), size(Z, 2));
end
off = ~logical(eye(n));
v = Z(off);
if any(~isfinite(v))
    error('copq_api:nan', 'Z contains empty or non-numeric values.');
end
if any(v < 0) || any(v > 4)
    error('copq_api:range', 'All values must be between 0 and 4.');
end
if all(v == 0)
    error('copq_api:zero', 'All values are zero.');
end
end

function r = pack_result(res, C)
rec = copq_recommendations(res, C);
r.Z = res.Z;
r.rowSumZ = res.rowSumZ;
r.colSumZ = res.colSumZ;
r.s = res.s;
r.X = res.X;
r.maxRowX = max(res.rowSumX);
r.maxColX = max(res.colSumX);
r.T = res.T;
r.D = res.D;
r.R = res.R;
r.P = res.P;
r.E = res.E;
r.meanP = res.meanP;
r.group = res.group;
r.quadrant = res.quadrant;
r.quadNum = res.quadNum;
r.rankP = res.rankP;
r.rankE = res.rankE;
r.weights = res.weights;
r.meanT = res.meanT;
r.sdT = res.sdT;
r.alpha1 = res.alpha1;
r.alpha2 = res.alpha2;
r.nSig1 = res.nSig1;
r.nSig2 = res.nSig2;
top = struct('from', {}, 'to', {}, 't', {});
for k = 1:size(res.top, 1)
    top(k).from = C.codes{res.top(k, 1)};
    top(k).to   = C.codes{res.top(k, 2)};
    top(k).t    = res.top(k, 3);
end
r.top = top;
f = struct('priority', {}, 'code', {}, 'tier', {}, 'D', {}, 'R', {}, 'P', {}, 'E', {}, ...
           'drives', {}, 'drivenBy', {});
for p = 1:numel(rec)
    f(p).priority = rec(p).priority;
    f(p).code     = rec(p).code;
    f(p).tier     = rec(p).tier;
    f(p).D        = rec(p).D;
    f(p).R        = rec(p).R;
    f(p).P        = rec(p).P;
    f(p).E        = rec(p).E;
    f(p).drives   = rec(p).drives;
    f(p).drivenBy = rec(p).drivenBy;
end
r.focus = f;
end

function s = engine_name()
if exist('OCTAVE_VERSION', 'builtin')
    s = ['GNU Octave ' OCTAVE_VERSION];
else
    s = ['MATLAB R' version('-release')];
end
end
