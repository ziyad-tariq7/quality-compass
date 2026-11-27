function gap = consensus_gap(A)
%CONSENSUS_GAP  Consensus gap between the averages of H and H-1 perspectives.
%   gap = consensus_gap(A) returns, in percent, the mean relative difference
%   |z_ij(H) - z_ij(H-1)| / z_ij(H) over the cells with z_ij(H) > 0
%   (Section 2.5.3). A value below 5% means more experts would not
%   materially change the average matrix.
H   = size(A, 3);
ZH  = mean(A, 3);
ZH1 = mean(A(:, :, 1:H-1), 3);
n   = size(A, 1);
mask = (ZH > 0) & ~logical(eye(n));
gap = 100 * mean(abs(ZH(mask) - ZH1(mask)) ./ ZH(mask));
end
