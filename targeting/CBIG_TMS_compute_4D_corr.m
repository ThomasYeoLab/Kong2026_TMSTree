function corr_mat = CBIG_TMS_compute_4D_corr(s_series, t_series)

% corr_mat = CBIG_TMS_compute_4D_corr(s_series, t_series)
%
% Compute the correlation between 4D matrix and 1D vector
%
% Input:
%   - s_series: 4D matrix (X x Y x Z x T)
%   - t_series: 1D vector (1 x T)
%
% Output:
%   - corr_mat: 3D matrix (X x Y x Z)
%
% Written by Ru(by) Kong and CBIG under CBIG TMS license

s_series = bsxfun(@minus, s_series, mean(s_series, 4));
s_series = bsxfun(@times, s_series, 1./sqrt(sum(s_series.^2, 4)));

t_series = bsxfun(@minus, t_series, mean(t_series, 2));
t_series = bsxfun(@times, t_series, 1./sqrt(sum(t_series.^2, 2)));

%corr_mat = s_series' * t_series;
%s_series is a X x Y x Z x T matrix
%t_series is a 1 x T matrix
% make s_series to be a 1 x T x X x Y x Z matrix
s_series_new(:,:,:,:,1) = s_series;
s_series_new = permute(s_series_new, [5 4 1 2 3]);
corr_mat(:,:,:) = mtimesx(s_series_new, t_series');
