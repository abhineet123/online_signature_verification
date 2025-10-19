function  [shape_feat_count,dynamic_feat_count]  = getSignatureFeatures(u,trial,n,no_of_samples)
% extracts features from unsegmented signature data
count_flag=0;
data_file_name=sprintf('Temp\\NU%d_Trial%d.mat',u,trial);
data_struct=load(data_file_name);
data_mat=data_struct.data_mat;

mean_features_mat=cell(no_of_samples,1);
for s=1:no_of_samples
    data=data_mat{s};
    [shape_feat,dynamic_feat]=extractAdditionalFeatures(data,1,0);
    if(~count_flag)
        shape_feat_count=length(shape_feat);
        dynamic_feat_count=length(dynamic_feat);
        count_flag=1;
    end
    tfeat=horzcat(shape_feat,dynamic_feat);
    if(s<=n)
        file_name=sprintf('Temp\\Feat_U%d_Trial%d_P1.txt',u,trial);
        dlmwrite(file_name,tfeat,'-append','delimiter',' ','precision','%012.6f');
    end
    mean_features_mat{s}=tfeat;
end
mean_feature_file=sprintf('Temp\\Feat_U%d_Trial%d.mat',u,trial);
save(mean_feature_file,'mean_features_mat');
end


