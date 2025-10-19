function [] = getPMV(u,trial,no_of_segments)
% extracts the mean, standard deviation and variance over the training 
% samples of each of the segments of the given user.

for i=1:no_of_segments
    sample_file_name=sprintf('Temp\\Feat_U%d_Trial%d_P%d.txt',u,trial,i);
    segment_features=importdata(sample_file_name);
    feat_mean(i,:)=mean(segment_features,1);
    feat_var(i,:)=var(segment_features,1);
    feat_std(i,:)=std(segment_features,1);
end
stat_file=sprintf('Temp\\Stat_Feat_U%d_Trial%d.mat',u,trial);
save(stat_file,'feat_mean','feat_var','feat_std');

dlmwrite(sprintf('Temp\\Mean_Feat_U%d_Trial%d.txt',u,trial),feat_mean,'delimiter','\t','precision','%012.6f');
dlmwrite(sprintf('Temp\\Var_Feat_U%d_Trial%d.txt',u,trial),feat_var,'delimiter','\t','precision','%012.6f');

end

