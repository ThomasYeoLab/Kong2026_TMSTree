function eucli = CBIG_TMS_cal_eucli_dist(cent1,cent2,dim)

% eucli = CBIG_TMS_cal_ejson_dist(cent1,cent2,dim)
%
% This function calculates the euclidean distance between two sets of
% centroids.
%
% Input:
%   - cent1: the first set of centroids
%   - cent2: the second set of centroids
%   - dim: the dimension along which the euclidean distance is calculated.
%          Default is 2.
%
% Output:
%   - eucli: the euclidean distance between the two sets of centroids
%
% Written by Ru(by) Kong and CBIG under CBIG TMS license

if(nargin < 3)
    dim = 2;
end
diff = (cent1 - cent2);
diff = sum(diff.^2,dim);
eucli = sqrt(diff);

end
