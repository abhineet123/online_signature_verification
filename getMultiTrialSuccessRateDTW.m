function [] = getMultiTrialSuccessRateDTW(minu,maxu,n,no_of_samples,result_folder_name,no_of_trials,varargin)
% obtains the percent of forgery test samples whose percent match with the
% training set is less than the minimum,mean and maximum values of the
% percent match over all the genuine test samples.
% Also calculates the mean difference between the percent mtches of the
% genuine and forgery test samples.

% Note that if running this program outside of 'fuzzyOSVwithDTW' the
% result_folder_name that needs to be specified is the complete path of
% the folder containing the result files (either binary or ASCII) relative
% to the directory containing this program.

% Optional arguments:

% 'read_text': set this to 'on' to read the result data from text (ASCII)
% files instead of the .mat (binary) files created during a normal run of
% 'fuzzyOSVwithDTW'. This option should be used when the text files created
% by 'fuzzyOSVwithDTW' are available but this function needs to be run
% separately.

% 'genuine_samples': use this option to specify the number of samples to
% treat as genuine samples in case this figure is different from the
% default 20. This value MUST be specified in case the result files were
% obtained by running 'fuzzyOSVwithDTW' on less than 20 samples.


% default values
no_of_genuine_samples=20;
read_text=1;

%processing optional arguments
no_of_opt_args=length(varargin);
if (rem(no_of_opt_args,2)==1)
    error('Optional parameters need to be specified in pairs');
else
    for i=1:2:(no_of_opt_args-1)
        switch varargin{i}
            case 'read_text'
                linear_opt=varargin{i+1};
                if(strcmp(linear_opt,'on'))
                    read_text=1;
                else if(strcmp(linear_opt,'off'))
                        read_text=0;
                    end
                end
            case 'genuine_samples'
                no_of_genuine_samples=varargin{i+1};
        end
    end
end

tmin=0;
tmean=0;
tmax=0;
fout=fopen(sprintf('%s\\SuccessRate_N%d.txt',result_folder_name,n),'w');
fprintf(fout,'          Minimum   Mean    Maximum\n');
for u=minu:maxu
    accuracy_mat=zeros(no_of_trials,3);
    for trial=1:no_of_trials
        cmin=0;
        cmean=0;
        cmax=0;
        if(read_text)
            match_file=sprintf('%s\\Result_U%d_T%d_Trial%d.txt',result_folder_name,u,n,trial);
            
            if(~exist(match_file,'file'))
                fprintf('File containing the results of matching not found.\n');
                return;
            end
            
            gres=dlmread(match_file,'\n',[n+1,0,no_of_genuine_samples,0]);
            fres=dlmread(match_file,'\n',[no_of_genuine_samples+2,0,no_of_samples+1,0]);
        else
            match_file=sprintf('%s\\Match_U%d_Trial%d.mat',result_folder_name,u,trial);
            
            if(~exist(match_file,'file'))
                fprintf('File containing the results of matching not found.\n');
                return;
            end
            match_struct=load(match_file);
            delete(match_file);
            gres=match_struct.genuine_match;
            fres=match_struct.forgery_match;
        end
        gmin=min(gres);
        gmean=mean(gres);
        gmax=max(gres);
        forged_sample_count=length(fres);
        for k=1:forged_sample_count
            if(fres(k)<gmin)
                cmin=cmin+1;
            end
            if(fres(k)<gmean)
                cmean=cmean+1;
            end
            if(fres(k)<gmax)
                cmax=cmax+1;
            end
        end
        pmin=(double(cmin)/double(forged_sample_count))*100;
        pmean=(double(cmean)/double(forged_sample_count))*100;
        pmax=(double(cmax)/double(forged_sample_count))*100;
        accuracy_mat(trial,:)=[pmin pmean pmax];
    end
    if(no_of_trials>1)
        mean_accuracy=mean(accuracy_mat);
    else
        mean_accuracy=accuracy_mat;
    end
    fprintf(fout,'User %2d:  %7.3f  %7.3f  %7.3f\n',u,mean_accuracy(1),mean_accuracy(2),mean_accuracy(3));
    tmin=tmin+mean_accuracy(1);
    tmean=tmean+mean_accuracy(2);
    tmax=tmax+mean_accuracy(3);
end
tmin=tmin/(maxu-minu+1);
tmean=tmean/(maxu-minu+1);
tmax=tmax/(maxu-minu+1);
fprintf(fout,'Average:  %7.3f  %7.3f  %7.3f\n',tmin,tmean,tmax);
fclose(fout);
end