function [] = readSignatureData( u,maxu,minu,no_of_samples,data_folder_name )
%UNTITLED4 Summary of this function goes here
%   Detailed explanation goes here
random_flag=0;
data_mat=cell(no_of_samples,1);
partition_indexes_mat=cell(no_of_samples,1);
for s=1:no_of_samples
    fname=sprintf('%s\\NU%dS%d.TXT',data_folder_name,u,s);
    while(~exist(fname,'file'))
        u_temp=floor(rand*(maxu-minu))+minu;
        if(u_temp==u)
            continue;
        end
        s_temp=floor(rand*(s-2))+1;
        fname=sprintf('%s\\NU%dS%d.TXT',data_folder_name,u_temp,s_temp);
        if(~random_flag)
            random_flag=1;
            fprintf('\nIncluding %d random forgery samples.\n',no_of_samples-s+1);
        end
    end
    data=importdata(fname);
    no_of_points=size(data,1);
    data=removeDuplicateTimeSamples(data);
    %data=removeDuplicatePositionSamples(data);
    data_mat{s}=data;
    partition_indexes=[1,no_of_points];
    partition_indexes_mat{s}=partition_indexes;
end
data_file_name=sprintf('Temp\\Original_NU%d.mat',u);
save(data_file_name,'data_mat');
partition_file_name=sprintf('Temp\\Original_PI_U%d.mat',u);
save(partition_file_name,'partition_indexes_mat');
%s=input('Press any key to continue.\n','s');
end
