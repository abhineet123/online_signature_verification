function [] =fuzzyOSVwithDTW(minu,maxu,n,no_of_samples,min_seg_points,varargin)
% Sample usage:
% fuzzyOSVwithDTW(1,94,5,30,5,'use_susig','on','use_mean','dom','pre_op','on','delete_files','off','use_adaptive',0.05,'cross_validate',5,'use_same_ratio','on','use_all_feat','off');
% fuzzyOSVwithDTW(1,40,5,40,5,'use_susig','off','use_mean','dom','pre_op','on','delete_files','off','use_adaptive',0.05,'cross_validate',5,'use_same_ratio','off','use_all_feat','off');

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
% min_seg_points= minimum number of points in a segment. Segments having
% fewer points will be merged together during the segmentation process.

% Opional arguments:

% 'save_figures': specify 'on' to save he figures of the signatures and
% their segmens in a subdirecory called 'Figures'

% 'use_mean': can be followed by:
% 1. 'features': specify this to use mean of segment  features to compare
% multiple segments of a test signaure that match wih a single segment of the
% prototype sample.
% 2. 'membership' or 'dom': specify this to use the mean of membership values(for TS model)
% or degrees of match(for Mamdani model) of multiple segments of a test signaure that match
% wih a single segment of the prototype sample.
% 3. 'off': specify this to combine multiple segments that match a single segment of the prototype
% sample into a single segment before evaluating is features and membership values.
% Default value is 'membership'

% 'pre_process': specify 'on' to carry out pre processing of the data
% including normalization. The result is stored in 'Norm_Data' folder.
% Default is 'off' assuming that preprocessed data is already present in
% this folder.

% 'delete_files': specify 'on' to delete the temporary files generated in the
% 'Temp' folder after their processing is done. Default is 'on'.

% 'partition_method: can be one of the following:
% 1.'vert': segmentation based on vertical extrema.
% 2.'horz': segmentation based on horizontal extrema.
% 3.'pen': segmentation based on pen-up status.
% 4.'time': segmentation based on time values.
% Default value is 'vert'.

% 'no_of_segments': This can be used to specify the number of segments in
% case the previous option is specified as 'time.In al other cases it is
% ignored.Default value is 10.

% 'cost_method': method to be used to determine he cost of matching two
% segments during DTW based matching of signature samples. Its values can
% be:
% 1.'euclidean': use Euclidean distance as the cost metric.
% 2.'manhattan': use Manhattan distance as the cost metric.
% 3.'dtw' : use DTW distance as the cost metric by applying DTW process
% recursively on individual segments.

% 'equalize': specify this as 'on' to use interpolaion to equalize
% the number of points in two segments and then taking their mean
% Euclidean/Manhattan distance as the cost measure. When it is 'off' DTW is
% applied recursively on the segments. Default value is 'off'

%  'pre_op': specify this as 'on' to perform segmentation and DTW based
%  matching before applying Fuzzy model. This can be turned 'off' to
%  directly apply the fuzzzy model assuming that the files created during a
%  previous run are still present in the 'Temp' folder. This latter option
%  can be useful for experimenting with the fuzzy model and getting quick
%  results instead of having to repeatedly and unnecessarily run the
%  segmentation and DTW part each time any change in fuzzy model needs to
%  be tested.Default is 'on'.

% 'use_mamdani': specify this as 'on' to use Mamdani fuzzy model instead of the
% TS model.Default is 'on'.

% 'use_susig': sepcify this as 'on' to use the SUSig database and 'off' to
% use the SVC database. Default is 'off'.

% 'maintain_ratio': sepcify this as 'on' to maintain the ration of x to y
% dimensions of signature samples during normalization. It is useful only when
% 'read_data' is not 'off'. Default is 'off'.

% 'cross_validate': specify this as 'off' to disable cross validation
% (default), otherwise the number of trials in the cross validation process
% must be specified along with it. If the number of trials is specified as 0,
% the random sample indices are read from a text file 'random_indices.txt'
% instead of being generated afresh. The number of trials is taken as the
% number of rows in this file with each row containing the sample indices for
% the respective trial.The cross validation process consists of
% selecting 'n' random samples from the genuine samples and training using
% these and testing using the remaining genuine samples(along with the forgeries).
% Each trial involves using distinct random samples.

% 'plot_eer': specify this as 'on' to display the plot of FAR/FRR vs
% threshold and also save it in the 'Figures' sub directory. Default is
% 'off'.

% 'use_subset': This can be specified along with the number of genuine
% samples in the training pool to use a subset of this pool for training or
% it can be specified as 'off' to not use the subset based training procedure(default).

global dtw_flag susig_flag data_folder_name result_folder_name maintain_ratio random_sample_indices

use_all_features=0;
use_same_ratio=1;
use_original=0;
delete_files=0;
no_of_segments=10;
cost_method='euclidean';
partitioning_method='vert';
read_data=0;
susig_flag=0;
save_segment_figures=0;
mean_flag=1;
feature_mean=0;
dtw_flag=1;
plot_eer=0;
mamdani_flag=1;
pre_op=1;
maintain_ratio=0;
no_of_trials=1;
cross_validation_flag=0;
no_of_genuine_samples=20;
subset_flag=0;
n1=0;
write_flag=1;
segment_only=0;
adaptive_flag=0;
min_fraction=0;

%----------------processing optional arguments----------------------------%

no_of_opt_args=length(varargin);
if (rem(no_of_opt_args,2)==1)
    error('Optional parameters need to be specified in pairs');
else
    for i=1:2:(no_of_opt_args-1)
        switch varargin{i}
            case 'save_figures'
                linear_opt=varargin{i+1};
                if(strcmp(linear_opt,'on'))
                    save_segment_figures=1;
                else if(strcmp(linear_opt,'off'))
                        save_segment_figures=0;
                    end
                end
            case 'use_mean'
                linear_opt=varargin{i+1};
                if(strcmp(linear_opt,'features')||strcmp(linear_opt,'feat'))
                    mean_flag=1;
                    feature_mean=1;
                else if(strcmp(linear_opt,'membership')||strcmp(linear_opt,'dom'))
                        mean_flag=1;
                        feature_mean=0;
                    else if(strcmp(linear_opt,'off'))
                            mean_flag=0;
                        end
                    end
                end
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
            case 'partition_method'
                partitioning_method=varargin{i+1};
            case 'cost_method'
                cost_method=varargin{i+1};
            case 'no_of_segments'
                no_of_segments=varargin{i+1};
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
            case 'use_mamdani'
                linear_opt=varargin{i+1};
                if(strcmp(linear_opt,'on'))
                    mamdani_flag=1;
                else if(strcmp(linear_opt,'off'))
                        mamdani_flag=0;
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
            case 'write_dtw_pairs'
                linear_opt=varargin{i+1};
                if(strcmp(linear_opt,'on'))
                    write_flag=1;
                else if(strcmp(linear_opt,'off'))
                        write_flag=0;
                    end
                end
            case 'segment_only'
                linear_opt=varargin{i+1};
                if(strcmp(linear_opt,'on'))
                    segment_only=1;
                else if(strcmp(linear_opt,'off'))
                        segment_only=0;
                    end
                end
            case 'use_all_feat'
                linear_opt=varargin{i+1};
                if(strcmp(linear_opt,'on'))
                    use_all_features=1;
                else if(strcmp(linear_opt,'off'))
                        use_all_features=0;
                    end
                end
            case 'use_same_ratio'
                linear_opt=varargin{i+1};
                if(strcmp(linear_opt,'on'))
                    use_same_ratio=1;
                else if(strcmp(linear_opt,'off'))
                        use_same_ratio=0;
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
            case 'use_adaptive'
                min_fraction=varargin{i+1};
                if(~strcmp(min_fraction,'off'))
                    adaptive_flag=1;
                else
                    adaptive_flag=0;
                end
        end
    end
end

%------------- done processing optional arguments ------------------------%

fprintf('\nUsing:\npartitioning_method=%s\ncost_method=%s\nequalize=%d\n\n',partitioning_method,cost_method,~dtw_flag);

if(~exist('Temp','dir'))
    mkdir('Temp');
else
    if(pre_op)
        delete('Temp/*.*');
    end
end
if(susig_flag)
    dataset='susig';
    if(use_original)
        data_folder_name='SUSig_Data_Original';
    else
        if(use_same_ratio)
            data_folder_name='SUSig_Norm_Data_Same_Ratio';
        else
            data_folder_name='SUSig_Norm_Data';
        end
    end
else
    dataset='svc';
    if(use_original)
        data_folder_name='SVC_Data_Original';
    else
        if(use_same_ratio)
            data_folder_name='SVC_Norm_Data_Same_Ratio';
        else
            data_folder_name='SVC_Norm_Data';
        end
    end
end
if(~exist(data_folder_name,'dir'))
    mkdir(data_folder_name);
end

%------------------------naming the result folder--------------------------%

if(mean_flag)
    result_folder_name=sprintf('U%d_U%d_N%d_S%d_Min%d_CV%d_Trial%d_%s_Mean%d_Feat%d_%s',minu,maxu,n,no_of_samples,min_seg_points,cross_validation_flag,no_of_trials,partitioning_method,mean_flag,feature_mean,dataset);
else
    result_folder_name=sprintf('U%d_U%d_N%d_S%d_Min%d_CV%d_Trial%d_%s_Mean%d_%s',minu,maxu,n,no_of_samples,min_seg_points,cross_validation_flag,no_of_trials,partitioning_method,mean_flag,dataset);
end
if(mamdani_flag)
    result_folder_name=sprintf('Results\\Mamdani\\%s',result_folder_name);
else
    result_folder_name=sprintf('Results\\TS\\%s',result_folder_name);
end
if(subset_flag)
    result_folder_name=sprintf('%s_subset',result_folder_name);
end
if(use_all_features)
    result_folder_name=sprintf('%s_all_features',result_folder_name);
end
if(use_original)
    result_folder_name=sprintf('%s_original',result_folder_name);
else
    if(use_same_ratio)
        result_folder_name=sprintf('%s_same_ratio',result_folder_name);
    else
        result_folder_name=sprintf('%s_normalized',result_folder_name);
    end
end
if(adaptive_flag)
    if(min_fraction<=0)
        error('Invalid minimum fraction specified.');
    else
        fprintf('\nUsing adaptive segmentation with minimum fraction of points=%f.\n',min_fraction);
        min_percent=floor(min_fraction*100);
        result_folder_name=sprintf('%s_adaptive_%d',result_folder_name,min_percent);
    end
else
    fprintf('\nUsing non adaptive segmentation.\n');
    result_folder_name=sprintf('%s_non_adaptive',result_folder_name);
end

%---------------------done naming the result folder-----------------------%

fprintf('Pre processed data read from folder: %s\nResults stored in folder: %s\n',data_folder_name,result_folder_name);

if(~exist(result_folder_name,'dir'))
    mkdir(result_folder_name);
end

segment_folder_name=sprintf('%s\\Segments',result_folder_name);
if(~exist(segment_folder_name,'dir'))
    mkdir(segment_folder_name);
end

if(read_data)
    if(susig_flag)
        readSUSigData(minu,maxu);
    else
        readSVCData(minu,maxu,no_of_samples);
    end
end
no_of_users=maxu-minu+1;
no_of_segments_mat=zeros(no_of_users,1);
global_start=tic;

total_samnple_count=no_of_samples;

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
    if(~pre_op)
        fprintf('Importing sample indices from a previous run...\n');
        random_sample_indices=importdata('Temp\\random_indices.dat');
        no_of_trials=size(random_sample_indices,1);
    else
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
    if(pre_op)
        if(adaptive_flag)
            min_seg_array=createSignatureSegments(u,partitioning_method,min_seg_points,total_samnple_count,save_segment_figures,no_of_segments,dataset,'use_adaptive',min_fraction);
        else
            min_seg_array=createSignatureSegments(u,partitioning_method,min_seg_points,total_samnple_count,save_segment_figures,no_of_segments,dataset);
        end
        segment_file_name=sprintf('%s\\segments_U%d.txt',segment_folder_name,u);
        dlmwrite(segment_file_name,min_seg_array,'delimiter','\t','precision','%-5d');
    end
    
    if(segment_only)
        continue;
    end
    
    for trial=1:no_of_trials
        
        if(no_of_trials>1)
            fprintf('\nRunning trial %d with following training samples:\n',trial);
            disp(random_sample_indices(trial,1:n));
        end
        
        if(pre_op)
            if(subset_flag)
                reorderSubsetTrainingData(u,trial,n,no_of_samples);
            else
                reorderData(u,trial,no_of_samples);
            end
            getTrainingDTWPairs(u,trial,n,cost_method);
            prototype_index=getPrototype(u,trial);
            getPrototypeDTWPairs(u,trial,n,no_of_samples,cost_method,prototype_index,write_flag);
        else
            prototype_file=sprintf('Temp\\prototype_index_U%d_Trial%d.dat',u,trial);
            prototype_index=importdata(prototype_file);
        end
        
        if(mamdani_flag)
            if(mean_flag)
                [no_of_segments,shape_feat_count,dynamic_feat_count]=getFeaturesMean(u,trial,n,no_of_samples,prototype_index,feature_mean,use_all_features);
                getPMV(u,trial,no_of_segments);
                if(feature_mean)
                    getDegreeOfMatch(u,trial,no_of_samples);
                else
                    getDegreeOfMatchMean(u,trial,no_of_samples);
                end
            else
                [no_of_segments,shape_feat_count,dynamic_feat_count]=getFeatures(u,trial,n,no_of_samples,prototype_index,use_all_features);
                getPMV(u,trial,no_of_segments);
                getDegreeOfMatch(u,trial,no_of_samples);
            end
            getTotalDegreeOfMatch(u,trial,no_of_samples,shape_feat_count,dynamic_feat_count,'use_general_parameters','off');
            getTotalDegreeOfAuthentication(u,trial,n,no_of_genuine_samples,no_of_samples);
        else if(mean_flag)
                [no_of_segments,~,~]=getFeaturesMean(u,trial,n,no_of_samples,prototype_index,feature_mean);
                getPMV(u,trial,no_of_segments);
                if(feature_mean)
                    no_of_features=getMembershipValues(u,no_of_samples);
                else
                    no_of_features=getMembershipValuesMean(u,no_of_samples);
                end
            else
                [no_of_segments,~,~]=getFeatures(u,trial,n,no_of_samples,prototype_index);
                getPMV(u,trial,no_of_segments);
                no_of_features=getMembershipValues(u,no_of_samples);
            end
            getTrainingMF(u,n,no_of_segments,no_of_features);
            testSignatureSamples(u,n,no_of_genuine_samples,no_of_samples,trial);
        end
        deleteMiscFiles(u,trial,'Temp');
        
    end
    if(subset_flag)
        getMeanAcceptanceValues(u,no_of_trials,no_of_genuine_samples-n,no_of_forged_samples);
    end
    
    no_of_segments_mat(u)=no_of_segments;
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



getGlobalErrorTradeoffCurve(minu,maxu,n,no_of_samples,result_folder_name,no_of_trials,dataset,1,100,0.1,'use_dtw','on');
getLocalErrorTradeoffCurves(minu,maxu,n,no_of_samples,result_folder_name,no_of_trials,dataset,1,100,0.1,'use_dtw','on');

fprintf('Adding files to archive......\n');
zip_file_name=sprintf('%s\\data_files.zip',result_folder_name);
zip(zip_file_name,'Temp');
deleteFilesDTW;

global_end=toc(global_start);

fprintf('Total Time Taken: %09.6f seconds\n\n',global_end);

end

