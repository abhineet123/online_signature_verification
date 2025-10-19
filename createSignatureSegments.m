function [min_seg_array] = createSignatureSegments(u,method,min_seg_points,no_of_samples,save_segment_figures,no_of_segments,dataset,varargin)
% creates segments of all the samples of the given user using the specified
% method. If a segment has fewer points than the minimum number specified,
% it will be merged with the next/previous segment depending on situation.

global data_folder_name
fprintf('\n createSignatureSegments \n');
adaptive_flag=0;
min_fraction=0;

if(strcmp(dataset,'svc'))
    susig_flag=0;
else if(strcmp(dataset,'susig'))
        susig_flag=1;
    else
        error('Invalid dataset specified.');
    end
end
%----------------processing optional arguments----------------------------%

no_of_opt_args=length(varargin);
if (rem(no_of_opt_args,2)==1)
    error('Optional parameters need to be specified in pairs');
else
    for i=1:2:(no_of_opt_args-1)
        switch varargin{i}
            case 'use_adaptive'
                min_fraction=varargin{i+1};
                if(~strcmp(min_fraction,'off'))
                    adaptive_flag=1;
                else
                    adaptive_flag=0;
                end
            case 'data_folder'
                data_folder_name=varargin{i+1};
        end
    end
end
%------------- done processing optional arguments ------------------------%
if(adaptive_flag)
    if(min_fraction<=0)
        error('Invalid minimum fraction specified.');
    else
        fprintf('Using %f as the minimum fraction of points in each segment.\n',min_fraction);
    end
end


data_mat=cell(no_of_samples,1);
partition_indexes_mat=cell(no_of_samples,1);
if(susig_flag)
    maxu=94;
else
    maxu=40;
end
minu=1;
random_flag=0;
min_seg_array=zeros(no_of_samples,2);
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
    data=removeDuplicateTimeSamples(data);
    %data=removeDuplicatePositionSamples(data);
    no_of_sig_points=size(data,1);
    
    if(adaptive_flag)
        min_points=floor(min_fraction*no_of_sig_points);
        if(min_points>min_seg_points)
            final_min_seg_points=min_points;
        else
            final_min_seg_points=min_seg_points;
        end
    end
    fprintf('min_fraction=%f no_of_sig_points=%d ',min_fraction,no_of_sig_points);
    fprintf('min_points=%d min_seg_points=%d final_min_seg_points=%d\n',min_points,min_seg_points,final_min_seg_points);
    min_seg_array(s,1)=final_min_seg_points;
    min_seg_array(s,2)=no_of_sig_points;
    data_mat{s}=data;
    switch method
        case 'vert'
            [partition_indexes,no_of_segments]=partitionByGeometricExtrema( data(:,2),final_min_seg_points );
        case 'horz'
            [partition_indexes,no_of_segments]=partitionByGeometricExtrema( data(:,1),final_min_seg_points );
        case 'pen'
            [partition_indexes,no_of_segments]=partitionByPenStatus( data(:,4),final_min_seg_points );
        case 'time'
            no_of_samples=size(data,1);
            partition_indexes=partitionByTime( no_of_samples,no_of_segments );
        otherwise
            [partition_indexes,no_of_segments]=partitionByGeometricExtrema( data(:,2),final_min_seg_points );
    end
    %partition_indexes=partition_indexes
    if(save_segment_figures)
        %plotSegments(u,s,data,partition_indexes,dataset);
        plotSegmentingPoints(u,s,data,partition_indexes,dataset );
        %response=input('Press any key to continue.\n','s');close all;
    end
    partition_indexes_mat{s}=partition_indexes;
    %fprintf('s=%d\n',s);
    %dlmwrite(sprintf('Temp\\PI_U%d_S%d.txt',u,s),partition_indexes,'delimiter',' ','precision','%5d');
end

data_file_name=sprintf('Temp\\Original_NU%d.mat',u);
save(data_file_name,'data_mat');
partition_file_name=sprintf('Temp\\Original_PI_U%d.mat',u);
save(partition_file_name,'partition_indexes_mat');
%s=input('Press any key to continue.\n','s');
end


