function [] = compressDataFiles(minu,maxu,no_of_trials,delete_files  )
%UNTITLED Summary of this function goes here
%   Detailed explanation goes here
for u=minu:maxu
    data_file_name=sprintf('Temp\\Original_NU%d.mat',u);
    data_mat=load(data_file_name);
    data_mat_cell{u}=data_mat;
    partition_file_name=sprintf('Temp\\Original_PI_U%d.mat',u);
    partition_indexes_mat=load(partition_file_name);
    
end

