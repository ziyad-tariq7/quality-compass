function W = kendall_w(A)
%KENDALL_W  Kendall's coefficient of concordance with tie correction.
%   W = kendall_w(A) treats each of the H perspectives as a rater and each
%   of the n(n-1) off-diagonal judgments as an item (H = 45, items = 272).
%   Ranks are mid-ranks for ties; the tie-corrected formula is used:
%       W = 12 S / ( m^2 (N^3 - N) - m * sum(T_j) )
%   No toolbox is required.
n = size(A, 1);
H = size(A, 3);
off = ~logical(eye(n));
N = sum(off(:));
Rk = zeros(H, N);
Tsum = 0;
for k = 1:H
    Ak = A(:, :, k);
    v = Ak(off);
    [Rk(k, :), t] = midrank(v(:)');
    Tsum = Tsum + t;
end
Rj = sum(Rk, 1);
S  = sum((Rj - mean(Rj)).^2);
W  = 12 * S / (H^2 * (N^3 - N) - H * Tsum);
end

function [r, tieTerm] = midrank(v)
% Mid-ranks of a row vector and the tie term sum(t^3 - t)
N = numel(v);
[sv, order] = sort(v);
r = zeros(1, N);
tieTerm = 0;
i = 1;
while i <= N
    j = i;
    while j < N && sv(j+1) == sv(i)
        j = j + 1;
    end
    r(order(i:j)) = (i + j) / 2;
    t = j - i + 1;
    tieTerm = tieTerm + (t^3 - t);
    i = j + 1;
end
end
