function [no_of_segments,shape_feat_count,dynamic_feat_count] = getFeaturesMean(u,trial,n,no_of_samples,prototype_index,feature_mean,use_all_features)
% This function first extracts the features of each of the segments of all the
% samples of the given user and then evaluates the mean of the features of
% all segments that match a particular segment of the prototype sample. It
% saves both the mean features as well as the individual features in
% different files.

fprintf('\ngetFeaturesMean \n');

count_flag=0;

mean_features_mat=cell(no_of_samples,1);
sample_features_mat=cell(no_of_samples,1);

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

max_seg=0;
max_seg2=0;
feature_flag=1;
for s=1:no_of_samples
    partition_indexes=partition_indexes_mat{s};
    dtw_pair=dtw_pairs_mat{s};
    sample_data=data_mat{s};
    
    %sample_data=importdata(sprintf('Norm_Data\\NU%dS%d.TXT',u,s));
    %pen_status=sample_data(:,4);
    %sample_data=sample_data(pen_status~=0,:);
    sample_partition_indexes=partition_indexes_mat{s};
    no_of_sample_segments=size(sample_partition_indexes,1);
    for p=1:no_of_sample_segments
        start_index=sample_partition_indexes(p,1);
        end_index=sample_partition_indexes(p,2);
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
            sample_features(p,:)=horzcat(shape_feat,dynamic_feat);
        else
            no_of_points=end_index-start_index+1;
            if(no_of_points>1)
                sample_features(p,:)=mean(seg_data);
            else
                sample_features(p,:)=seg_data;
            end
        end
        if(s<=n)
            file_name=sprintf('Temp\\U%d_Trial%d_P%d.txt',u,trial,p);
            if(p>max_seg)
                max_seg=p;
                if(exist(file_name,'file'))
                    delete(file_name);
                end
            end
            %feat_mat(p,s,:)=tfeat(p,:);
            dlmwrite(file_name,sample_features(p,:),'-append','delimiter',' ','precision','%012.6f');
        end
        
    end
    %dlmwrite(sprintf('Temp\\P_U%d_S%d.txt',u,s),sample_features,'delimiter',' ','precision','%012.6f');
    sample_features_mat{s}=sample_features;
    if(s==prototype_index)
        temp_mat=1:no_of_segments;
        segment_match=repmat(temp_mat',1,2);
    else
        [~,segment_match] = getMatchingIndexes(dtw_pair,no_of_segments,partition_indexes);
    end
    for p=1:no_of_segments
        start_index=segment_match(p,1);
        end_index=segment_match(p,2);
        temp_feat=sample_features(start_index:end_index,:);
        if(end_index>start_index)
            tfeat(p,:)=mean(temp_feat);
        else if(end_index==start_index)
                tfeat(p,:)=temp_feat;
            else
                s=input('Error in segmentation. Press any key to continue.\n','s');
            end
        end
        if(s<=n)
            file_name=sprintf('Temp\\Feat_U%d_Trial%d_P%d.txt',u,trial,p);
            if(p>max_seg2)
                max_seg2=p;
                if(exist(file_name,'file'))
                    delete(file_name);
                end
            end
            %feat_mat(p,s,:)=tfeat(p,:);
            if(feature_mean)
                dlmwrite(file_name,tfeat(p,:),'-append','delimiter',' ','precision','%012.6f');
            else
                dlmwrite(file_name,temp_feat,'-append','delimiter',' ','precision','%012.6f');
            end
        end
    end
    mean_features_mat{s}=tfeat;
    %dlmwrite(sprintf('Temp\\Feat_U%d_S%d.txt',u,s),tfeat,'delimiter',' ','precision','%012.6f');
end

mean_feature_file=sprintf('Temp\\Feat_U%d_Trial%d.mat',u,trial);
sample_feature_file=sprintf('Temp\\P_U%d_Trial%d.mat',u,trial);
save(mean_feature_file,'mean_features_mat');
save(sample_feature_file,'sample_features_mat');

end

