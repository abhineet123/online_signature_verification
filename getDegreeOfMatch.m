function [] = getDegreeOfMatch(u,trial,no_of_samples)
% obtains the degree of match of each segment of all the samples of the
% given user using the mean feature value of all the segments matching to
% particular segment of the prototype sample.

fprintf('getDegreeOfMatch\n');

dom_mat_cell=cell(no_of_samples,1);
ts_rule=importdata('TS_rule_tri.txt');

mean_feature_file=sprintf('Temp\\Feat_U%d_Trial%d.mat',u,trial);
sample_sruct=load(mean_feature_file);
mean_features_mat=sample_sruct.mean_features_mat;

dtw_file=sprintf('Temp\\DTW_U%d_Trial%d.mat',u,trial);
dtw_struct=load(dtw_file);
dtw_pairs_mat=dtw_struct.dtw_pairs_mat;

stat_file=sprintf('Temp\\Stat_Feat_U%d_Trial%d.mat',u,trial);
stat_struct=load(stat_file);
feat_mean=stat_struct.feat_mean;
feat_var=stat_struct.feat_var;
%feat_std=stat_struct.feat_std;
no_of_segments=size(feat_var,1);
no_of_features=size(feat_var,2);
dist_count=0;
for s=1:no_of_samples
    sample_features=mean_features_mat{s};
    dtw_pairs=dtw_pairs_mat{s};
    dom_mat=zeros(no_of_segments,no_of_features);
    for p=1:no_of_segments
        mean_dom=zeros(1,no_of_features);
        for k=1:no_of_features
            xm=feat_mean(p,k);
            xv=feat_var(p,k);
            %xstd=feat_std(p,k);
            x=sample_features(p,k);
            if(xv==0)
                fprintf('\nEncountered zero variance.\nU=%3d S=%3d Segment=%3d Feat=%3d\n',u,s,p,k);
            end
            norm_factor=sqrt(xv+1);
            dist=abs(x-xm)./norm_factor;
            dist_count=dist_count+1;
            dist_mat(dist_count,1)=dist;
            ts_mv=getTriangularMembershipValue(dist,ts_rule(1),ts_rule(2),ts_rule(3));
            mean_dom(k)=ts_mv*100;
        end
        dom_mat(p,:)=mean_dom;
    end
    
    dlmwrite(sprintf('Temp\\DOM_U%d_Trial%d_S_%d.txt',u,trial,s),dom_mat,'delimiter','\t','precision','%12.6f');
    dom_mat_cell{s}=dom_mat;
end

dom_file=sprintf('Temp\\DOM_U%d_Trial%d.mat',u,trial);
save(dom_file,'dom_mat_cell');
dist_mat=sort(dist_mat);
dlmwrite(sprintf('Temp\\Dist_U%d_Trial%d.txt',u,trial),dist_mat,'delimiter','\t','precision','%12.6f');
end




