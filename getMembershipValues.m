function [no_of_features] = getMembershipValues( u,no_of_samples )
% obtains the fuzzy membership values of each segment of all the samples of the
% given user using the mean feature value of all the segments matching a
% particular segment of the prototype sample.

fprintf('\n getMembershipValues \n');

%following are the parameter values of the Gaussian membership function.
para_s=0.1;
para_t=1.4;

mf_mat_cell=cell(no_of_samples,1);

%mean_features=importdata(sprintf('Temp\\Mean_Feat_U%d.txt',u));
%var_features=importdata(sprintf('Temp\\Var_Feat_U%d.txt',u));

stat_file=sprintf('Temp\\Stat_Feat_U%d.mat',u);
stat_struct=load(stat_file);
feat_mean=stat_struct.feat_mean;
feat_var=stat_struct.feat_var;
feat_std=stat_struct.feat_std;

no_of_segments=size(feat_mean,1);
no_of_features=size(feat_mean,2);

mean_feature_file=sprintf('Temp\\Feat_U%d.mat',u);
sample_sruct=load(mean_feature_file);
mean_features_mat=sample_sruct.mean_features_mat;

for s=1:no_of_samples
    sample_features=mean_features_mat{s};
    %sample_features=importdata(sprintf('Temp\\Feat_U%d_S%d.txt',u,s));
    mf_mat=zeros(no_of_segments,no_of_features);
    for i=1:no_of_segments
        mean_mf=zeros(1,no_of_features);
        for k=1:no_of_features
            xm=feat_mean(i,k);
            xv=feat_std(i,k);
            x=sample_features(i,k);
            mean_mf(k)=GaussMF(para_s,para_t,x,xm,xv);
            if(isnan(mean_mf(k))||isinf(mean_mf(k)))
                fprintf('Invalid membership value obtained with:\n x=%f\n xm=%f\n xv=%f.\n',x,xm,xv);
            end
            %temp_mf(j,k)=x(k);
        end
        mf_mat(i,:)=mean_mf;
    end
    mf_mat_cell{s}=mf_mat;
    %dlmwrite(sprintf('Temp\\MF_U%d_S%d.txt',u,s),mf_mat,'delimiter',' ','precision','%012.6f');
end
mf_file=sprintf('Temp\\MF_U%d.mat',u);
save(mf_file,'mf_mat_cell');
end

