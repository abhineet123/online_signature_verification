function [] = getEqualErrorRate2(minu,maxu,result_folder_name,no_of_samples,n,varargin)
% Calculates the Equal Error Rate as the point of intersection of the plots
% of False Acceptance Rate and False Rejection Rate.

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

% 'plot': set this to 'on' to display the plots of FAR and FRR against
% threshold for each user. This will cause the program to pause and wait
% for a key press after the processing is completed for each user.

% default values
no_of_genuine_samples=20;
read_text=0;
plot_flag=0;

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
            case 'plot'
                linear_opt=varargin{i+1};
                if(strcmp(linear_opt,'on'))
                    plot_flag=1;
                else if(strcmp(linear_opt,'off'))
                        plot_flag=0;
                    end
                end
        end
    end
end
threshold_diff=0.001;
eer_mat=zeros(maxu-minu+1,1);
eer_count=0;
fout=fopen(sprintf('%s\\EER_N%d.txt',result_folder_name,n),'w');
for u=minu:maxu
    if(read_text)
        match_file=sprintf('%s\\Result_U%d_T%d.txt',result_folder_name,u,n);
        gres=dlmread(match_file,'\n',[n+1,0,no_of_genuine_samples,0]);
        fres=dlmread(match_file,'\n',[no_of_genuine_samples+2,0,no_of_samples+1,0]);
    else
        match_file=sprintf('%s\\Match_U%d.mat',result_folder_name,u);
        match_struct=load(match_file);
        %delete(match_file);
        gres=match_struct.genuine_match;
        fres=match_struct.forgery_match;
    end
    sort_gres=sort(gres);
    genuine_count=length(gres);
    forgery_count=length(fres);
    eer_flag=0;
    threshold=sort_gres(1);
    trial_count=0;
    while(~eer_flag)
        trial_count=trial_count+1;
        false_acceptance_count=0;
        for k=1:forgery_count
            if(fres(k)>=threshold)
                false_acceptance_count=false_acceptance_count+1;
            end
        end
        false_rejection_count=0;
        for k=1:genuine_count
            if(gres(k)<threshold)
                false_rejection_count=false_rejection_count+1;
            end
        end
        false_acceptance_rate=double(false_acceptance_count)/double(forgery_count)*100;
        false_rejection_rate=double(false_rejection_count)/double(genuine_count)*100;
        far_mat(trial_count)=false_acceptance_rate;
        frr_mat(trial_count)=false_rejection_rate;
        thresh_mat(trial_count)=threshold;
        if(~eer_flag)
            if(false_rejection_rate==false_acceptance_rate)
                eer_flag=1;
                eer=false_rejection_rate;
            else if(false_rejection_rate>false_acceptance_rate)
                    eer_flag=1;
                    if(i>1)
                        l1=[thresh_mat(trial_count-1),far_mat(trial_count-1),thresh_mat(trial_count),far_mat(trial_count)];
                        l2=[thresh_mat(trial_count-1),frr_mat(trial_count-1),thresh_mat(trial_count),frr_mat(trial_count)];
                        [~,eer]=lineintersect(l1,l2);
                    end
                end
            end
        end
        threshold=threshold+threshold_diff;
    end
    eer_count=eer_count+1;
    eer_mat(eer_count)=eer;
    if(~eer_flag)
        fprintf('Not found EER for user %d\n',u);
        s=input('Press any key to continue.\n','s');
    else
        fprintf('EER for user %d= %f\n',u,eer);
        fprintf(fout,'%f\n',eer);
    end
    if(plot_flag)
        %frr_mat=frr_mat
        %far_mat=far_mat
        plot(thresh_mat,frr_mat,thresh_mat,far_mat);
        legend('FRR','FAR');
        s=input('Press any key to continue.\n','s');
    end
    clear thresh_mat frr_mat far_mat;
end
mean_eer=mean(eer_mat);
fprintf('Mean EER= %f\n',mean_eer);
fprintf(fout,'\nMean EER= %f\n',mean_eer);
fclose(fout);
end

