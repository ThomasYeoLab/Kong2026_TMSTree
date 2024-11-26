function ras = CBIG_TMS_convert_tkras2ras(tkras,normnii)

% ras = CBIG_TMS_convert_tkras2ras(tkras,normnii)
%
% This function converts the coordinates in tkRAS space to RAS space.
%
% Inputs:
%   - tkras: a Nx3 matrix of coordinates in tkRAS space
%   - normnii: the path to the .norm.nii.gz nifti file
%
% Output:
%   - ras: a Nx3 matrix of coordinates in RAS space
%
% Written by Ru(by) Kong and CBIG under CBIG TMS license

x = MRIread(normnii);
Norig = x.vox2ras;
Torig = x.tkrvox2ras;
ras_new = Norig*inv(Torig)*[tkras ones(size(tkras,1),1)]';
ras = ras_new(1:3,:)';