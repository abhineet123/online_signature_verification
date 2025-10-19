function [no_of_segments,shape_feat_count,dynamic_feat_count] = getFeatures(u,trial,n,no_of_samples,prototype_index,use_all_features)
% This function extracts the features of each of the segments of all the
% samples of the given user by treating one segment as a concatenation of
% all the segments that match a particular segment of the prototype sample during DTW matching.

fprintf('\ngetFeatures\n');

count_flag=0;

mean_features_mat=cell(no_of_samples,1);
partiion_file_name=sprintf('Temp\\PI_U%d_Trial%d.mat',u,trial);
partition_struct=load(partiion_file_name);
partition_indexes_mat=partition_struct.partition_indexes_mat;
proto_partition_indexes=partition_indexes_mat{prototype_index};
no_of_segments=size(proto_partition_indexes,1);

data_file_name=sprintf('Temp\\NU%d_Trial%d.mat',u,trial);
data_struct=load(data_file_name);
data_mat=data_struct.data_mat;

dtw_file=sprintf('Temp\\DTW_U%d_Trial%d.mat',u,trial);
dtw_struct=load(dtw_file);
dtw_pairs_mat=dtw_struct.dtw_pairs_mat;

feature_flag=1;
max_seg=0;
for s=1:no_of_samples
    partition_indexes=partition_indexes_mat{s};
    dtw_pair=dtw_pairs_mat{s};
    %fprintf('s=%d\n',s);
    sample_data=data_mat{s};
    %sample_file=sprintf('Norm_Data\\NU%dS%d.TXT',u,s);
    %sample_data=importdata(sample_file);
    
    if(s==prototype_index)
        matching_indexes=proto_partition_indexes;
    else
        [matching_indexes,~]=getMatchingIndexes(dtw_pair,no_of_segments,partition_indexes);
    end
    for p=1:no_of_segments
        start_index=matching_indexes(p,1);
        end_index=matching_indexes(p,2);
        seg_data=sample_data(start_index:end_index,:);
        if(feature_flag)
            %shape_feat=extractShapeFeatures(seg_data);
            %dyn_feat=extractDynamicFeatures2(seg_data);
            %tfeat(p,:)=shape_feat;
            %tfeat(p,:)=horzcat(shape_feat,dyn_feat);
            if(use_all_features)
                [shape_feat,dynamic_feat]=extractAdditionalFeatures(seg_data,0,1);
            else
                [shape_feat,dynamic_feat]=extractFeatures(seg_data);
            end
            if(~count_flag)
                shape_feat_count=length(shape_feat);
                dynamic_feat_count=length(dynamic_feat);
                count_flag=1;
            end            
            tfeat(p,:)=horzcat(shape_feat,dynamic_feat);
        else
            no_of_points=end_index-start_index+1;
            if(no_of_points>1)
                tfeat(p,:)=mean(seg_data);
            else
                tfeat(p,:)=seg_data;
            end
        end
        if(s<=n)
            file_name=sprintf('Temp\\Feat_U%d_Trial%d_P%d.txt',u,trial,p);
            if(p>max_seg)
                max_seg=p;
                if(exist(file_name,'file'))
                    delete(file_name);
                end
            end
            %feat_mat(p,s,:)=tfeat(p,:);
            dlmwrite(file_name,tfeat(p,:),'-append','delimiter',' ','precision','%012.6f');
        end
    end
    mean_features_mat{s}=tfeat;
    %dlmwrite(sprintf('Temp\\Feat_U%d_S%d.txt',u,s),tfeat,'delimiter',' ','precision','%012.6f');
end
mean_feature_file=sprintf('Temp\\Feat_U%d_Trial%d.mat',u,trial);
save(mean_feature_file,'mean_features_mat');
end