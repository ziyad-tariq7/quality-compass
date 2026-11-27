function res = dematel_analysis(Z, opts)
%DEMATEL_ANALYSIS  Classical DEMATEL computation (Stages 4 and 5 of the project).
%   res = dematel_analysis(Z) runs the DEMATEL method on an n x n average
%   direct-relation matrix Z (rows influence columns, scale 0-4).
%   res = dematel_analysis(Z, opts) accepts optional settings:
%     opts.balancedTol : |D-R| below this value is "Balanced"   (default 0.01)
%     opts.topN        : number of strongest relations returned (default 20)
%
%   Steps (exactly as in the report):
%     Stage 4  s = max( max row sum of Z , max column sum of Z )
%              X = Z / s
%     Stage 5  T = X (I - X)^-1
%              D = row sums of T  (influence given)
%              R = column sums of T (influence received)
%              Prominence  P = D + R
%              Relation    E = D - R   (>0 net cause, <0 net effect)
%              Quadrants with the mean prominence:
%                I  : P >= mean, E > 0   core cause
%                II : P <  mean, E > 0   driving cause
%                III: P <  mean, E < 0   independent effect
%                IV : P >= mean, E < 0   core effect
%              Significant relations: t_ij > mean(T)  and  t_ij > mean(T)+SD(T)
%
%   The output struct res contains every intermediate result.

if nargin < 2, opts = struct(); end
if ~isfield(opts, 'balancedTol'), opts.balancedTol = 0.01; end
if ~isfield(opts, 'topN'),        opts.topN = 20;          end

Z = double(Z);
n = size(Z, 1);
if size(Z, 2) ~= n
    error('dematel_analysis:size', 'Z must be a square matrix.');
end
Z(logical(eye(n))) = 0;                      % diagonal is not rated

% ---------------- Stage 4: normalization ----------------
rowSumZ = sum(Z, 2);
colSumZ = sum(Z, 1);
s = max(max(rowSumZ), max(colSumZ));
if s <= 0
    error('dematel_analysis:zero', 'All entries of Z are zero; nothing to analyse.');
end
X = Z / s;

% ---------------- Stage 5: total-relation matrix ----------------
I = eye(n);
T = X / (I - X);                             % = X * inv(I - X)

D = sum(T, 2);                               % influence given   (n x 1)
R = sum(T, 1)';                              % influence received (n x 1)
P = D + R;                                   % prominence
E = D - R;                                   % net relation
meanP = mean(P);

% Group and quadrant
group    = cell(n, 1);
quadrant = cell(n, 1);
quadNum  = zeros(n, 1);
for i = 1:n
    if abs(E(i)) < opts.balancedTol
        group{i} = 'Balanced';  quadrant{i} = 'On the axis';  quadNum(i) = 0;
    elseif E(i) > 0
        group{i} = 'Cause';
        if P(i) >= meanP
            quadrant{i} = 'I (core cause)';        quadNum(i) = 1;
        else
            quadrant{i} = 'II (driving cause)';    quadNum(i) = 2;
        end
    else
        group{i} = 'Effect';
        if P(i) >= meanP
            quadrant{i} = 'IV (core effect)';      quadNum(i) = 4;
        else
            quadrant{i} = 'III (independent effect)'; quadNum(i) = 3;
        end
    end
end

% Ranks (1 = highest)
rankP = rank_desc(P);
rankE = rank_desc(E);

% DEMATEL importance weights: w_i = sqrt(P^2 + E^2), normalized to sum 1
wRaw = sqrt(P.^2 + E.^2);
weights = wRaw / sum(wRaw);

% ---------------- Significant relations ----------------
meanT = mean(T(:));
sdT   = std(T(:));                           % sample SD (as MATLAB std)
off   = ~logical(eye(n));
alpha1 = meanT;
alpha2 = meanT + sdT;
nSig1  = sum(T(off) > alpha1);
nSig2  = sum(T(off) > alpha2);

% Strongest relations (off-diagonal), sorted descending
Toff = T; Toff(~off) = -Inf;
[vals, idx] = sort(Toff(:), 'descend');
k = min(opts.topN, n*(n-1));
[ri, ci] = ind2sub([n n], idx(1:k));
top = [ri, ci, vals(1:k)];

% ---------------- Output ----------------
res.n        = n;
res.Z        = Z;
res.rowSumZ  = rowSumZ;
res.colSumZ  = colSumZ';
res.s        = s;
res.X        = X;
res.rowSumX  = sum(X, 2);
res.colSumX  = sum(X, 1)';
res.T        = T;
res.D        = D;
res.R        = R;
res.P        = P;
res.E        = E;
res.meanP    = meanP;
res.group    = group;
res.quadrant = quadrant;
res.quadNum  = quadNum;
res.rankP    = rankP;
res.rankE    = rankE;
res.weights  = weights;
res.meanT    = meanT;
res.sdT      = sdT;
res.alpha1   = alpha1;
res.alpha2   = alpha2;
res.nSig1    = nSig1;
res.nSig2    = nSig2;
res.top      = top;          % [from, to, t_ij]
res.opts     = opts;
end

function r = rank_desc(v)
% Rank 1 = largest value
[~, order] = sort(v, 'descend');
r = zeros(size(v));
r(order) = 1:numel(v);
end
