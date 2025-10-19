function [feature_mean,feature_var] = getGeneralParameters( minu,maxu,no_of_samples,no_of_features,data_folder_name,db)

no_of_users=maxu-minu+1;
total_samples=no_of_users*no_of_samples;
features_mat=zeros(total_samples,no_of_features);
sample_count=0;

for u=minu:maxu
    for s=1:no_of_samples
        filename=sprintf('%s\\NU%dS%d.txt',data_folder_name,u,s);
        data=importdata(filename);
        data=removeDuplicateTimeSamples(data);
        [shape_feat,dynamic_feat]=extractAdditionalFeatures(data,1,0);
        tfeat=horzcat(shape_feat,dynamic_feat);
        sample_count=sample_count+1;
        features_mat(sample_count,:)=tfeat;
        fprintf('Done user %d sample %d.\n',u,s);
    end
end

feature_mean=mean(features_mat);
feature_var=var(features_mat);

feature_file=sprintf('general_features_%s.txt',db);
dlmwrite(feature_file,features_mat,'delimiter','\t','precision','%012.6f');
mean_file=sprintf('general_mean_%s.txt',db);
dlmwrite(mean_file,feature_mean,'delimiter','\t','precision','%012.6f');
var_file=sprintf('general_var_%s.txt',db);
dlmwrite(var_file,feature_var,'delimiter','\t','precision','%012.6f');

parameter_file=sprintf('general_parameters_%s.mat',db);
save(parameter_file,'feature_mean','feature_var');

end

