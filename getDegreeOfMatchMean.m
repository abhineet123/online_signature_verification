function [] = getDegreeOfMatchMean(u,trial,no_of_samples)
% obtains the degree of match for each segment of all the samples of the
% given user and then finds the mean degree of match of all segments that
% match a particular segment of the prototype sample.

% This program imports the parameters for the TS fuzzy model from a file
% called 'TS_rule_tri.txt' which should specify three values a,b and c that
% define the triangular membership function used here. Consult 'getTotalDegreeOfAuthentication.m' 
% for more details.

fprintf('getDegreeOfMatchMean\n');

dom_mat_cell=cell(no_of_samples,1);
ts_rule=importdata('TS_rule_tri.txt');

sample_feature_file=sprintf('Temp\\P_U%d_Trial%d.mat',u,trial);
sample_sruct=load(sample_feature_file);
sample_features_mat=sample_sruct.sample_features_mat;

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
    sample_features=sample_features_mat{s};
    dtw_pairs=dtw_pairs_mat{s};
    dom_mat=zeros(no_of_segments,no_of_features);
    for p=1:no_of_segments
        [matching_imdexes,no_of_matches]=getIndexesOfOccurence(dtw_pairs,p);        
        temp_dom=zeros(no_of_matches,no_of_features);
        for j=1:no_of_matches
            for k=1:no_of_features
                xm=feat_mean(p,k);
                xv=feat_var(p,k);
                %xstd=feat_std(p,k);
                norm_factor=sqrt(xv+1);
                x=sample_features(matching_imdexes(j),k);
                if(xv==0)
                    %fprintf('\nEncountered zero variance.\nU=%3d S=%3d Segment=%3d Feat=%3d\n',u,s,p,k);                    
                end                
                dist=abs(x-xm)./norm_factor;
                dist_count=dist_count+1;
                dist_mat(dist_count,1)=dist;
                ts_mv=getTriangularMembershipValue(dist,ts_rule(1),ts_rule(2),ts_rule(3));                
                temp_dom(j,k)=ts_mv*100;
            end
        end
        if(no_of_matches>1)
            mean_dom=mean(temp_dom);
        else
            mean_dom=temp_dom;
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




