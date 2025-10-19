function [no_of_features] = getMembershipValuesMean( u,no_of_samples )
% obtains the fuzzy membership value of each segment of all the samples of the
% given user and then finds the mean membership value of all segments that
% match a particular segment of the prototype sample.

fprintf('\n getMembershipValuesMean \n');
para_s=0.1;
para_t=1.4;

mf_mat_cell=cell(no_of_samples,1);

%feat_mean=importdata(sprintf('Temp\\Mean_Feat_U%d.txt',u));
%feat_std=importdata(sprintf('Temp\\Var_Feat_U%d.txt',u));

stat_file=sprintf('Temp\\Stat_Feat_U%d.mat',u);
stat_struct=load(stat_file);
feat_mean=stat_struct.feat_mean;
feat_var=stat_struct.feat_var;
feat_std=stat_struct.feat_std;

no_of_segments=size(feat_mean,1);
no_of_features=size(feat_mean,2);

sample_feature_file=sprintf('Temp\\P_U%d.mat',u);
sample_sruct=load(sample_feature_file);
sample_features_mat=sample_sruct.sample_features_mat;

dtw_file=sprintf('Temp\\DTW_U%d.mat',u);
dtw_struct=load(dtw_file);
dtw_pairs_mat=dtw_struct.dtw_pairs_mat;

for s=1:no_of_samples
    sample_features=sample_features_mat{s};
    %sample_features=importdata(sprintf('Temp\\P_U%d_S%d.txt',u,s));
    dtw_pairs=dtw_pairs_mat{s};
    mf_mat=zeros(no_of_segments,no_of_features);
    for i=1:no_of_segments
        [matching_imdexes,no_of_matches]=getIndexesOfOccurence(dtw_pairs,i);
        xm=feat_mean(i,:);
        xv=feat_std(i,:);
        temp_mf=zeros(no_of_matches,no_of_features);
        for j=1:no_of_matches
            x=sample_features(matching_imdexes(j),:);
            for k=1:no_of_features
                temp_mf(j,k)=GaussMF(para_s,para_t,x(k),xm(k),xv(k));
                if(isnan(temp_mf(j,k))||isinf(temp_mf(j,k)))
                    fprintf('Invalid membership value obtained with:\n x=%f\n xm=%f\n xv=%f.\n',x(k),xm(k),xv(k));
                end
            end
        end
        if(no_of_matches>1)
            mean_mf=mean(temp_mf);
        else
            mean_mf=temp_mf;
        end
        mf_mat(i,:)=mean_mf;
    end
    mf_mat_cell{s}=mf_mat;
    %dlmwrite(sprintf('Temp\\MF_U%d_S%d.txt',u,s),mf_mat,'delimiter',' ','precision','%012.6f');
end

mf_file=sprintf('Temp\\MF_U%d.mat',u);
save(mf_file,'mf_mat_cell');

end