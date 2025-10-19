function [] = getTrainingMF( u,n,no_of_segments,no_of_features )
% obtains the membership values of each segment for all training samples
% ans stores each such data in a separate matrix.

mf_file=sprintf('Temp\\MF_U%d.mat',u);
mf_sruct=load(mf_file);
mf_mat_cell=mf_sruct.mf_mat_cell;

tdata_mat=cell(no_of_segments,1);
for p=1:no_of_segments
    tdata=zeros(n,no_of_features);
    for s=1:n
        mdata=mf_mat_cell{s};
        tdata(s,:)=mdata(p,:);
    end
    tdata_mat{p}=tdata;
end

tdata_file=sprintf('Temp\\MF_U%dT.mat',u);
save(tdata_file,'tdata_mat');

end

