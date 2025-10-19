function [] = getMultiTrialEqualErrorRate(minu,maxu,n,no_of_samples,result_folder_name,no_of_trials,varargin)
% Calculates the Equal Error Rate as the point of intersection of the plots
% of False Acceptance Rate and False Rejection Rate. It uses a different
% threshold and thus calculates an individual EER for each trial of each
% user.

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
% threshold for each user. It also saves these plots in the 'Figures' subdirectory.
% This will cause the program to pause and wait
% for a key press after the processing is completed for each user.

% default values
no_of_genuine_samples=20;
read_text=1;
plot_flag=0;
method='dtw';

font_size=18;
line_width=1.5;
marker_size=15;

color1='k';
color2='k';
line_style1='-';
line_style2='--';
marker1='o';
marker2='^';

if(~exist('Plots','dir'))
    mkdir('Plots');
end

%-------------------processing optional arguments-------------------------%

no_of_opt_args=length(varargin);
if (rem(no_of_opt_args,2)==1)
    error('Optional parameters need to be specified in pairs');
else
    for i=1:2:(no_of_opt_args-1)
        switch varargin{i}
            case 'use_dtw'
                linear_opt=varargin{i+1};
                if(strcmp(linear_opt,'on'))
                    method='dtw';
                else if(strcmp(linear_opt,'off'))
                        method='no_dtw';
                    end
                end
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
%-----------------done processing optional arguments----------------------%


eer_mat=zeros(maxu-minu+1,1);
eer_count=0;
fout=fopen(sprintf('%s\\EER_N%d.txt',result_folder_name,n),'w');
for u=minu:maxu
    user_eer_mat=zeros(no_of_trials,1);
    for trial=1:no_of_trials
        if(plot_flag)
            h=figure;
        end
        if(read_text)
            match_file=sprintf('%s\\Result_U%d_T%d_Trial%d.txt',result_folder_name,u,n,trial);
            
            if(~exist(match_file,'file'))
                error('File containing the results of matching not found');
            end
            
            gres=dlmread(match_file,'\n',[n+1,0,no_of_genuine_samples,0]);
            fres=dlmread(match_file,'\n',[no_of_genuine_samples+2,0,no_of_samples+1,0]);
        else
            match_file=sprintf('%s\\Match_U%d_Trial%d.mat',result_folder_name,u,trial);
            
            if(~exist(match_file,'file'))
                error('File containing the results of matching not found');
            end
            match_struct=load(match_file);
            %delete(match_file);
            gres=match_struct.genuine_match;
            fres=match_struct.forgery_match;
        end
        gres=unique(gres);
        sort_gres=sort(gres);
        genuine_count=length(gres);
        forgery_count=length(fres);
        far_mat=zeros(genuine_count,1);
        frr_mat=zeros(genuine_count,1);
        thresh_mat=zeros(genuine_count,1);
        eer_flag=0;
        for i=1:genuine_count
            threshold=sort_gres(i);
            false_acceptance_count=length(find(fres>=threshold));
            false_acceptance_rate=double(false_acceptance_count)/double(forgery_count)*100;
            false_rejection_rate=double(i-1)/double(genuine_count)*100;
            far_mat(i)=false_acceptance_rate;
            frr_mat(i)=false_rejection_rate;
            thresh_mat(i)=threshold;
            if(~eer_flag)
                if(false_rejection_rate==false_acceptance_rate)
                    eer_flag=1;
                    eer_val=false_rejection_rate;
                    eer_thr=threshold;
                else if(false_rejection_rate>false_acceptance_rate)
                        eer_flag=1;
                        if(i>1)
                            l1=[thresh_mat(i-1),far_mat(i-1),thresh_mat(i),far_mat(i)];
                            l2=[thresh_mat(i-1),frr_mat(i-1),thresh_mat(i),frr_mat(i)];
                            [eer_thr,eer_val]=lineintersect(l1,l2);
                        end
                    end
                end
            end
        end
        %[eer_thr,eer_val,~,~] = intersections(frr_mat,thresh_mat,far_mat,thresh_mat);
        if(~eer_flag)
            fprintf('Not found EER for user %d in trial %d\n',u,trial);
            s=input('Press any key to continue.\n','s');
        end
        
        user_eer_mat(trial)=eer_val;
        if(plot_flag)
            %frr_mat=frr_mat
            %far_mat=far_mat
            hold on;
            grid on;
            plot(thresh_mat,frr_mat,'LineWidth',line_width,'Color',color1,'LineStyle',line_style1);
            plot(thresh_mat,far_mat,'LineWidth',line_width,'Color',color2','LineStyle',line_style2);
            legend('FRR','FAR');
            xlabel('Threshold(%)','FontSize',font_size);
            ylabel('FAR/FRR(%)','FontSize',font_size);
            plot(eer_thr,eer_val,'Marker','.','MarkerEdgeColor','k','MarkerSize',marker_size);
            file_name= sprintf('Plots\\trial_level_FAR_FRR_Plot_U%d_Trial%d_%s.jpg',u,trial,method);
            saveas(h,file_name);
            hold off;
            %close all;
            %s=input('Press any key to continue.\n','s');
        end
        %s=input('Press any key to continue.\n','s');
    end
    user_mean_eer=mean(user_eer_mat);
    fprintf('Mean Trial level EER for user %d= %f\n',u,user_mean_eer);
    fprintf(fout,'%f\n',user_mean_eer);
    eer_count=eer_count+1;
    eer_mat(eer_count)=user_mean_eer;
end
mean_eer=mean(eer_mat);
fprintf('Mean Trial level EER= %f\n',mean_eer);
fprintf(fout,'\nMean EER= %f\n',mean_eer);
fclose(fout);
end

