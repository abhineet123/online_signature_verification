function [] = reorderData(u,trial,no_of_samples)
% reorders raw data as well as partitioning information of different
% samples according to the indexes specified in the 'trial' row of 'random_sample_indices'

global random_sample_indices

sample_index=random_sample_indices(trial,:);
no_of_genuine_samples=size(sample_index,2);
%fprintf('Reordering data according to following sample indexes:\n');
%disp(sample_index);

data_file_name=sprintf('Temp\\Original_NU%d.mat',u);
data_struct=load(data_file_name);
old_data_mat=data_struct.data_mat;

partiion_file_name=sprintf('Temp\\Original_PI_U%d.mat',u);
partition_struct=load(partiion_file_name);
old_partition_indexes_mat=partition_struct.partition_indexes_mat;

data_mat=cell(no_of_samples,1);
partition_indexes_mat=cell(no_of_samples,1);

for s=1:no_of_samples
   if(s<=no_of_genuine_samples)
        sample_id=sample_index(s);
    else
        sample_id=s;
   end
    data_mat{s}=old_data_mat{sample_id};
    partition_indexes_mat{s}=old_partition_indexes_mat{sample_id};
end

data_file_name=sprintf('Temp\\NU%d_Trial%d.mat',u,trial);
save(data_file_name,'data_mat');
partition_file_name=sprintf('Temp\\PI_U%d_Trial%d.mat',u,trial);
save(partition_file_name,'partition_indexes_mat');


end

