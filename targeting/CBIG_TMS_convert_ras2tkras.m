function tkras=CBIG_TMS_convert_ras2tkras(ras,normnii)
    x=MRIread(normnii);
    Norig=x.vox2ras;
    Torig=x.tkrvox2ras;
    ras_new = Torig*inv(Norig)*[ras ones(size(ras,1),1)]';
    tkras = ras_new(1:3,:)';