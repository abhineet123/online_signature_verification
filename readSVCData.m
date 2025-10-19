function [] = readSVCData(minu,maxu,no_of_samples,varargin)
% reads and preprocesses raw SVC data

fprintf('Reading and pre processing SVC data....\n');
global data_folder_name maintain_ratio

maintain_ratio=0;
pre_process=1;

%processing optional arguments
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

if(~exist(data_folder_name,'dir'))
    mkdir(data_folder_name);
end

diff_flag=0;
for u=minu:maxu
    %fout=fopen(sprintf('MNMXDFU%d.txt',u),'w');
    for s=1:no_of_samples
        fname=sprintf('SVC_Data\\U%dS%d.TXT',u,s);
        data=dlmread(fname,' ',1,0);
        data_dim=size(data,2);
        %data(:,[4,data_dim])= data(:,[data_dim,4]);
        if(pre_process)
            data=preProcessData(data,diff_flag);
        end
        dlmwrite(sprintf('%s\\NU%dS%d.txt',data_folder_name,u,s),data,'delimiter','\t','precision','%012.6f');
    end
    fprintf('User %2d done.\n',u);
end

end

