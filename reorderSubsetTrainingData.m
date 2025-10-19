function [] = reorderSubsetTrainingData(u,trial,n,no_of_samples)
% reorders raw data as well as partitioning information of different
% samples according to the indexes specified in the 'trial' row of 'random_sample_indices'

global random_sample_indices

sample_index=random_sample_indices(trial,:);
n1=size(sample_index,2);
%fprintf('Reordering data according to following sample indexes:\n');
%disp(sample_index);

data_file_name=sprintf('Temp\\Original_NU%d.mat',u);
data_struct=load(data_file_name);
old_data_mat=data_struct.data_mat;

partiion_file_name=sprintf('Temp\\Original_PI_U%d.mat',u);
partition_struct=load(partiion_file_name);
old_partition_indexes_mat=partition_struct.partition_indexes_mat;

total_sample_count=no_of_samples+(n1-n);
data_mat=cell(no_of_samples,1);
partition_indexes_mat=cell(no_of_samples,1);
sample_count=0;
for s=1:total_sample_count
    if((s>n)&&(s<=n1))
        continue;
    end
    if(s<=n)
        sample_id=sample_index(s);
    else if(s>n1)
            sample_id=s;
        end
    end
    sample_count=sample_count+1;
    data_mat{sample_count}=old_data_mat{sample_id};
    partition_indexes_mat{sample_count}=old_partition_indexes_mat{sample_id};
end

data_file_name=sprintf('Temp\\NU%d_Trial%d.mat',u,trial);
save(data_file_name,'data_mat');
partition_file_name=sprintf('Temp\\PI_U%d_Trial%d.mat',u,trial);
save(partition_file_name,'partition_indexes_mat');


end

