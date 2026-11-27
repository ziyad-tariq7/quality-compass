function s = copq_now(kind)
%COPQ_NOW  Current date/time as text. kind = 'display' or 'file'.
if nargin < 1, kind = 'display'; end
if exist('OCTAVE_VERSION', 'builtin')
    if strcmp(kind, 'file'), s = strftime('%Y%m%d_%H%M%S', localtime(time()));
    else, s = strftime('%Y-%m-%d %H:%M:%S', localtime(time())); end
else
    if strcmp(kind, 'file'), s = char(datetime('now', 'Format', 'yyyyMMdd_HHmmss'));
    else, s = char(datetime('now', 'Format', 'yyyy-MM-dd HH:mm:ss')); end
end
end
