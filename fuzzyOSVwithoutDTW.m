function [] =fuzzyOSVwithoutDTW(minu,maxu,n,no_of_samples,varargin)
% This program assumes that the following 5 files, specifying the parameters
% for the TS and Mamdani fuzzy models used here, are present in the folder
% containing it.
% 1. antecedent_dynamic_tri.txt
% 2. antecedent_shape_tri.txt
% 3. consequent_tri.txt
% 4. rule_base.txt
% 5. TS_rule_tri.txt
% Details of files 1-4 can be found in 'getTotalDegreeOfAuthentication.m'
% while those for file 5 can be found in 'getDegreeOfMatchMean.m'


% Usage: fuzzyOSV(minu,maxu,n,no_of_samples,min_seg_points,varargin) where:

% Compulsary arguments:

% minu,maxu: minimum and maximum user IDs for which the program is to be
% run
% n=number of training samples per user
% no_of_samples=total number of samples per user to consider. This should
% not be more than 30 for SUSig data and 40 for SVC data.


global dtw_flag susig_flag data_folder_name result_folder_name maintain_ratio random_sample_indices

% default values of parameters
use_original=1;
min_seg_points=0;
delete_files=1;
partitioning_method='time';
read_data=0;
susig_flag=0;
dtw_flag=1;
plot_eer=0;
pre_op=1;
maintain_ratio=0;
no_of_trials=1;
cross_validation_flag=0;
no_of_genuine_samples=20;
subset_flag=0;
n1=0;
segment_only=0;

%----------------processing optional arguments----------------------------%

no_of_opt_args=length(varargin);
if (rem(no_of_opt_args,2)==1)
    error('Optional parameters need to be specified in pairs');
else
    for i=1:2:(no_of_opt_args-1)
        switch varargin{i}
            case 'read_data'
                linear_opt=varargin{i+1};
                if(strcmp(linear_opt,'susig'))
                    read_data=1;
                    susig_flag=1;
                else if(strcmp(linear_opt,'svc'))
                        read_data=1;
                        susig_flag=0;
                    else if(strcmp(linear_opt,'off'))
                            read_data=0;
                        end
                    end
                end
            case 'use_susig'
                linear_opt=varargin{i+1};
                if(strcmp(linear_opt,'on'))
                    susig_flag=1;
                else if(strcmp(linear_opt,'off'))
                        susig_flag=0;
                    end
                end
            case 'delete_files'
                linear_opt=varargin{i+1};
                if(strcmp(linear_opt,'on'))
                    delete_files=1;
                else if(strcmp(linear_opt,'off'))
                        delete_files=0;
                    end
                end
            case 'plot_eer'
                linear_opt=varargin{i+1};
                if(strcmp(linear_opt,'on'))
                    plot_eer=1;
                else if(strcmp(linear_opt,'off'))
                        plot_eer=0;
                    end
                end
            case 'use_subset'
                linear_opt=varargin{i+1};
                if(~strcmp(linear_opt,'off'))
                    subset_flag=1;
                    n1=linear_opt;
                end
            case 'cross_validate'
                linear_opt=varargin{i+1};
                if(~strcmp(linear_opt,'off'))
                    cross_validation_flag=1;
                    no_of_trials=linear_opt;
                end
            case 'equalize'
                linear_opt=varargin{i+1};
                if(strcmp(linear_opt,'on'))
                    dtw_flag=0;
                else if(strcmp(linear_opt,'off'))
                        dtw_flag=1;
                    end
                end
            case 'pre_op'
                linear_opt=varargin{i+1};
                if(strcmp(linear_opt,'on'))
                    pre_op=1;
                else if(strcmp(linear_opt,'off'))
                        pre_op=0;
                    end
                end
            case 'maintain_ratio'
                linear_opt=varargin{i+1};
                if(strcmp(linear_opt,'on'))
                    maintain_ratio=1;
                else if(strcmp(linear_opt,'off'))
                        maintain_ratio=0;
                    end
                end
            case 'use_original'
                linear_opt=varargin{i+1};
                if(strcmp(linear_opt,'on'))
                    use_original=1;
                else if(strcmp(linear_opt,'off'))
                        use_original=0;
                    end
                end
        end
    end
end

%------------- done processing optional arguments ------------------------%

if(~exist('Temp','dir'))
    mkdir('Temp');
else
    if(pre_op)
        delete('Temp/*.*');
    end
end

if(susig_flag)
    dataset='susig';
    if(~use_original)
        data_folder_name='SUSig_Norm_Data_Same_Ratio';
    else
        data_folder_name='SUSig_Data_Original';
    end
else
    dataset='svc';
    if(~use_original)
        data_folder_name='SVC_Norm_Data_Same_Ratio';
    else
        data_folder_name='SVC_Data_Original';
    end
end

if(~exist(data_folder_name,'dir'))
    mkdir(data_folder_name);
end

%------------------------naming the result folder--------------------------%

result_folder_name=sprintf('NO_SEGMENTATION_U%d_U%d_N%d_S%d_CV%d_Trial%d_%s',minu,maxu,n,no_of_samples,cross_validation_flag,no_of_trials,dataset);
result_folder_name=sprintf('Results\\Mamdani\\%s',result_folder_name);


if(subset_flag)
    result_folder_name=sprintf('%s_subset',result_folder_name);
end


if(~use_original)
    result_folder_name=sprintf('%s_same_ratio',result_folder_name);
else
    result_folder_name=sprintf('%s_original',result_folder_name);
end

%---------------------done naming the result folder-----------------------%

fprintf('Pre processed data read from folder: %s\nResults stored in folder: %s\n',data_folder_name,result_folder_name);

if(~exist(result_folder_name,'dir'))
    mkdir(result_folder_name);
end
if(read_data)
    if(susig_flag)
        readSUSigData(minu,maxu);
    else
        readSVCData(minu,maxu,no_of_samples);
    end
end
global_start=tic;

if(subset_flag)
    if(n1<n)
        fprintf('Too few samples in the training pool.\n');
        return;
    end
    fprintf('Using subset training by selecting %d training samples from a pool of %d genuine samples.\n',n,n1);
    no_of_unused_samples=n1-n;
    no_of_samples=no_of_samples-no_of_unused_samples;
    no_of_genuine_samples=no_of_genuine_samples-no_of_unused_samples;
end

if(cross_validation_flag)
    if(no_of_trials==0)
        fprintf('Reading sample indices from text file...\n');
        random_sample_indices=importdata('random_indices.txt');
        no_of_trials=size(random_sample_indices,1);
    else
        if(subset_flag)
            random_sample_indices=getRandomIndices(n,n1,no_of_trials);
        else
            random_sample_indices=getRandomIndices(n,no_of_genuine_samples,no_of_trials);
        end
    end
    indices_file=sprintf('%s\\random_indices.txt',result_folder_name);
    dlmwrite(indices_file,random_sample_indices,'delimiter',' ','precision','%-5d');
else
    random_sample_indices=1:no_of_genuine_samples;
end

no_of_forged_samples=no_of_samples-no_of_genuine_samples;

fprintf('Using %d samples out of which %d are genuine and %d are forged.\n',no_of_samples,no_of_genuine_samples,no_of_forged_samples);

for u=minu:maxu
    c=clock;
    fprintf('\nProcessing User %d.\n\tStarted: %02d:%02d:%06.3f',u,c(4),c(5),c(6));
    tstart=tic;
    readSignatureData(u,maxu,minu,no_of_samples,data_folder_name);
    for trial=1:no_of_trials
        if(no_of_trials>1)
            fprintf('\nRunning trial %d with following training samples:\n',trial);
            disp(random_sample_indices(trial,1:n));
        end
        if(pre_op)
            if(subset_flag)
                reorderSubsetTrainingData(u,trial,n,no_of_samples,trial);
            else
                reorderData(u,trial,no_of_samples);
            end
        end
        [shape_feat_count,dynamic_feat_count]=getSignatureFeatures(u,trial,n,no_of_samples);
        getPMV(u,trial,1);
        getSignatureDegreeOfMatch(u,trial,no_of_samples);
        getTotalDegreeOfMatch(u,trial,no_of_samples,shape_feat_count,dynamic_feat_count,'use_general_parameters',dataset);
        getTotalDegreeOfAuthentication( u,trial,n,no_of_genuine_samples,no_of_samples,'use_dtw','off');
        delete('Temp/*.txt');
    end
    
    if(subset_flag)
        getMeanAcceptanceValues(u,no_of_trials,no_of_genuine_samples-n,no_of_forged_samples);
    end
    
    tend=toc(tstart);
    c=clock;
    fprintf('\tDone: %02d:%02d:%06.3f\tTime Taken: %09.6f seconds\n',c(4),c(5),c(6),tend);
    if(delete_files)
        deleteFilesDTW;
    end
end

if(segment_only)
    return;
end

if(subset_flag)
    if(plot_eer)
        getEqualErrorRate(minu,maxu,result_folder_name,no_of_samples,n,'plot','on');
    else
        getEqualErrorRate(minu,maxu,result_folder_name,no_of_samples,n,'plot','off');
    end
    getSuccessRateDTW(minu,maxu,result_folder_name,no_of_samples,n,min_seg_points,partitioning_method);
else
    if(plot_eer)
        getMultiTrialEqualErrorRate(minu,maxu,n,no_of_samples,result_folder_name,no_of_trials,'plot','on');
    else
        getMultiTrialEqualErrorRate(minu,maxu,n,no_of_samples,result_folder_name,no_of_trials,'plot','off');
    end
    getMultiTrialSuccessRateDTW(minu,maxu,n,no_of_samples,result_folder_name,no_of_trials);
end

getLocalErrorTradeoffCurves(minu,maxu,n,no_of_samples,result_folder_name,no_of_trials,dataset,1,100,0.1,'use_dtw','off');
getGlobalErrorTradeoffCurve(minu,maxu,n,no_of_samples,result_folder_name,no_of_trials,dataset,1,100,0.1,'use_dtw','off');

global_end=toc(global_start);
fprintf('Total Time Taken: %09.6f seconds\n\n',global_end);
end

