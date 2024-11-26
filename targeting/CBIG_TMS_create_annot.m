function CBIG_TMS_create_annot(lh_labels,rh_labels,colors,lh_filename,rh_filename)

% CBIG_TMS_create_annot(lh_labels,rh_labels,colors,lh_filename,rh_filename)
%
% This function creates annotation files for the left and right hemispheres
% based on the input labels and colors. The input labels are the cluster
% labels, and the input colors are the colors for each cluster. The
% annotation files are saved as lh_filename.annot and rh_filename.annot.
%
% Inputs:
%   - lh_labels: a vector of labels for the left hemisphere
%   - rh_labels: a vector of labels for the right hemisphere
%   - colors: a matrix of colors for each cluster
%   - lh_filename: the filename for the left hemisphere annotation file
%   - rh_filename: the filename for the right hemisphere annotation file
%
% Written by Ru(by) Kong and CBIG under CBIG TMS license

ct.table = colors;

ct.table(:,4)=0;
ct.table(:,5)=ct.table(:,1)+ct.table(:,2).*(2^8)+ct.table(:,3).*(2^16);
ct.numEntries=size(ct.table,1);
ct.orig_tab='MyColorLUT';
for k=1:ct.numEntries; ct.struct_names{k,1}=['cluster_' num2str(k-1) '_LH']; end;
tmp=ct.table(:,5);
lh_labels=lh_labels+1;
rh_labels=rh_labels+1;
for j=1:ct.numEntries; lh_labels(lh_labels==j)=tmp(j); end;
for j=1:ct.numEntries; rh_labels(rh_labels==j)=tmp(j); end;

write_annotation(lh_filename, 0:(length(lh_labels)-1), lh_labels, ct);
write_annotation(rh_filename, 0:(length(rh_labels)-1), rh_labels, ct);
end

