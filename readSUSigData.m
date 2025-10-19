function [valid_id] = readSUSigData(minu,maxu,varargin)
% reads and preprocesses raw SUSig data

global data_folder_name maintain_ratio
fprintf('Reading and pre processing SUSig data....\n');

maintain_ratio=0;
pre_process=1;

%-------------------processing optional arguments-------------------------%

no_of_opt_args=length(varargin);
if (rem(no_of_opt_args,2)==1)
    error('Optional parameters need to be specified in pairs');
else
    for i=1:2:(no_of_opt_args-1)
        switch varargin{i}
            case 'output_folder'
                data_folder_name=varargin{i+1};
            case 'maintain_ratio'
                linear_opt=varargin{i+1};
                if(strcmp(linear_opt,'on'))
                    maintain_ratio=1;
                else if(strcmp(linear_opt,'off'))
                        maintain_ratio=0;
                    end
                end
            case 'pre_process'
                linear_opt=varargin{i+1};
                if(strcmp(linear_opt,'on'))
                    pre_process=1;
                else if(strcmp(linear_opt,'off'))
                        pre_process=0;
                    end
                end
        end
    end
end

%-------------------done processing optional arguments---------------------%

if(~exist(data_folder_name,'dir'))
    mkdir(data_folder_name);
end

fprintf('Saving preprocessed data to folder %s\n',data_folder_name);
valid_id=0;
no_of_samples=10;
diff_flag=0;
for u=minu:maxu
    total_sample_count=0;
    for session=1:3
        for sample=1:no_of_samples
            total_sample_count=total_sample_count+1;
            if(session==3)
                file_name=sprintf('SUSig_Data\\%03d_f_%d.sig',u,sample);
            else
                file_name=sprintf('SUSig_Data\\%03d_%d_%d.sig',u,session,sample);
            end
            data=importdata(file_name);
            data=data(:,[1,2,3,5,4]);
            pen_down_data=data(:,4);
            pen_down_data=1-pen_down_data;
            data(:,4)=pen_down_data;
            if(pre_process)
                data=preProcessData(data,diff_flag);
            end
            dlmwrite(sprintf('%s\\NU%dS%d.txt',data_folder_name,u,total_sample_count),data,'delimiter','\t','precision','%012.6f');
        end
    end
    fprintf('Done with user %d\n',u);
end
end



