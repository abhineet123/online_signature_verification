function [] = createFuzzySets(u,n,prototype_index)
%UNTITLED Summary of this function goes here
%   Detailed explanation goes here
proto_part_ndexes=importdata(sprintf('Temp\\PI_U%d_S%d.txt',u,prototype_index));
%proto_data=importdata(sprintf('Norm_Data\\NU%dS%d.TXT',u,prototype_index));
sample_features_mat=cell(n,1);
for s=1:n
    sample_features_mat{s}=importdata(sprintf('Temp\\P_U%d_S%d.txt',u,s));
end
proto_features=sample_features_mat{prototype_index};
%proto_features=importdata(sprintf('Temp\\PU%dS%dM.txt',u,prototype_index));
no_of_features=size(proto_features,2);
no_of_segments=size(proto_part_ndexes,1);
mean_features=zeros(no_of_segments,no_of_features);
var_features=zeros(no_of_segments,no_of_features);
for i=1:no_of_segments
   segment_features=zeros(n,no_of_features);
    for s=1:n
        sample_features=sample_features_mat{s};
        if(s==prototype_index)
           segment_features(s,:)=sample_features(i,:);
           continue;
        end
        %sample_part_ndexes=importdata(sprintf('Temp\\PIU%dS%dM.txt',u,s));
        %sample_data=importdata(sprintf('Norm_Data\\NU%dS%d.TXT',u,s));
        %sample_features=importdata(sprintf('Temp\\PU%dS%dM.txt',u,s));
        if(s>prototype_index)
            index1=1;
            index2=2;
            s1=prototype_index;
            s2=s;
        else
            index1=2;
            index2=1;
            s1=s;
            s2=prototype_index;
        end
        dtw_pairs=importdata(sprintf('Temp\\DTW_U%d_S%d_S%d.txt',u,s1,s2));
        [matching_imdexes,no_of_matches]=getIndexesOfOccurence(dtw_pairs,i,index1,index2);
        temp_features=zeros(no_of_matches,no_of_features);
        for j=1:no_of_matches
            temp_features(j,:)=sample_features(matching_imdexes(j),:);
        end
        if(no_of_matches>1)
            temp_mean_feat=mean(temp_features);
        else
            temp_mean_feat=temp_features;
        end
        segment_features(s,:)=temp_mean_feat;        
    end
    mean_features(i,:)=mean(segment_features);
    var_features(i,:)=var(segment_features);
    dlmwrite(sprintf('Temp\\Feat_U%d_P%d.txt',u,i),segment_features,'delimiter',' ','precision','%012.6f');
end

dlmwrite(sprintf('Temp\\Mean_Feat_U%d.txt',u),mean_features,'delimiter',' ','precision','%012.6f');
dlmwrite(sprintf('Temp\\Var_Feat_U%d.txt',u),var_features,'delimiter',' ','precision','%012.6f');

end

