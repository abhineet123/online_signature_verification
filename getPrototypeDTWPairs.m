function [] = getPrototypeDTWPairs( u,trial,n,no_of_samples,cost_method,prototype_index,write_flag)
% obtains the matching pairs of each of the testing samples of the given
% user with respect to the prototype sample of that user.

fprintf('\n getPrototypeDTWPairs \n');

if(~exist('Output','dir'))
    mkdir('Output');
end

partiion_file_name=sprintf('Temp\\PI_U%d_Trial%d.mat',u,trial);
partiion_struct=load(partiion_file_name);
partition_indexes_mat=partiion_struct.partition_indexes_mat;
proto_partition_indexes=partition_indexes_mat{prototype_index};
no_of_segments=size(proto_partition_indexes,1);

fprintf('prototype_index=%-5d\n',prototype_index);

data_file_name=sprintf('Temp\\NU%d_Trial%d.mat',u,trial);
data_struct=load(data_file_name);
data_mat=data_struct.data_mat;
proto_data=data_mat{prototype_index};
dtw_pairs_mat=cell(no_of_samples,1);
for s=1:n
    if(s==prototype_index)
        temp_mat=1:no_of_segments;
        dtw_pairs=repmat(temp_mat',1,2);
    else if(s<prototype_index)
            dtw_pairs=importdata(sprintf('Temp\\DTW_U%d_Trial%d_S%d_S%d.txt',u,trial,s,prototype_index));
            dtw_pairs=dtw_pairs(:,[2,1]);
            
        else
            dtw_pairs=importdata(sprintf('Temp\\DTW_U%d_Trial%d_S%d_S%d.txt',u,trial,prototype_index,s));
        end
    end
    if(write_flag)
        path_file_name=sprintf('Output\\DTW_U%d_Trial%d_S%d_S%d.txt',u,trial,prototype_index,s);
        dlmwrite(path_file_name,dtw_pairs,'delimiter','\t','precision','%2d');
    end
    dtw_pairs_mat{s}=dtw_pairs;
end

for s=n+1:no_of_samples
    fprintf('s=%-5d\n',s);
    %sample_file=sprintf('Norm_Data\\NU%dS%d.TXT',u,s);
    sample_data=data_mat{s};
    sample_partition_indexes=partition_indexes_mat{s};
    [path,~]=getOptimalWarpingPath(proto_data(:,1:3),proto_partition_indexes,sample_data(:,1:3),sample_partition_indexes,cost_method);
    if(write_flag)
        path_file_name=sprintf('Output\\DTW_U%d_Trial%d_S%d_S%d.txt',u,trial,prototype_index,s);
        dlmwrite(path_file_name,path,'delimiter','\t','precision','%2d');
    end
    dtw_pairs_mat{s}=path;
    %dlmwrite(sprintf('Temp\\DTW_U%d_S%d_S%d.txt',u,prototype_index,s),path,'delimiter',' ','precision','%5d');
end

dtw_file=sprintf('Temp\\DTW_U%d_Trial%d.mat',u,trial);
save(dtw_file,'dtw_pairs_mat');

end




