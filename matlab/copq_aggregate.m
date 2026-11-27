function Z = copq_aggregate(A, idx)
%COPQ_AGGREGATE  Average direct-relation matrix (Stage 3, Section 2.5.3).
%   Z = copq_aggregate(A) returns z_ij = (1/H) * sum_k a_ij(k) over all
%   H matrices in the n x n x H array A.
%   Z = copq_aggregate(A, idx) averages only the perspectives in idx
%   (used for the subgroup analysis of Table 2.11).
if nargin > 1 && ~isempty(idx)
    A = A(:, :, idx);
end
H = size(A, 3);
Z = sum(A, 3) / H;
end
