function [] = getTrainingDTWPairs(u,trial,n,cost_method)
% obtains the matching segment pairs of each pair of training samples of
% the given user using the process of dynamic time warping.


fprintf('\n getTrainingDTWPairs \n');

partiion_file_name=sprintf('Temp\\PI_U%d_Trial%d.mat',u,trial);
partiion_struct=load(partiion_file_name);
partition_indexes_mat=partiion_struct.partition_indexes_mat;

dist_mat=zeros(n,n);
data_file_name=sprintf('Temp\\NU%d_Trial%d.mat',u,trial);
data_struct=load(data_file_name);
data_mat=data_struct.data_mat;
for s=1:n-1
    data1=data_mat{s};
    partition_indexes1=partition_indexes_mat{s};
    for s2=s+1:n
        fprintf('s=%-5d s2=%-5d\n',s,s2);
        data2=data_mat{s2};
        partition_indexes2=partition_indexes_mat{s2};
        [path,dist]=getOptimalWarpingPath(data1(:,1:3),partition_indexes1,data2(:,1:3),partition_indexes2,cost_method);
        dlmwrite(sprintf('Temp\\DTW_U%d_Trial%d_S%d_S%d.txt',u,trial,s,s2),path,'delimiter',' ','precision','%5d');
        dist_mat(s,s2)=dist;
        dist_mat(s2,s)=dist;
    end
end
dist_file=sprintf('Temp\\DTW_dist_U%d_Trial%d.mat',u,trial);
save(dist_file,'dist_mat');
dlmwrite(sprintf('Temp\\DTW_dist_U%d_Trial%d.txt',u,trial),dist_mat,'delimiter',' ','precision','%5d');
end




