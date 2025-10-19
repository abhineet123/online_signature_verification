function [] = getLocalErrorTradeoffCurves(minu,maxu,n,no_of_samples,result_folder_name,no_of_trials,db,min_thr,max_thr,dthr,varargin)
% Calculates the Equal Error Rate as the point of intersection of the plots
% of FAR and FRR with threshold by considering a single threshold for all
% the trials of the same user.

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

font_size=18;
line_width=1.5;
marker_size=15;

xmin=0;
xmax=100;
ymin=0;
ymax=100;

far_frr_plot=0;
read_text=1;
no_of_genuine_samples=20;
method='dtw';

color1='r';
color2='b';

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
            case 'xmax'
                xmax=varargin{i+1};
            case 'ymax'
                ymax=varargin{i+1};
            case 'genuine_samples'
                no_of_genuine_samples=varargin{i+1};
            case 'read_text'
                linear_opt=varargin{i+1};
                if(strcmp(linear_opt,'on'))
                    read_text=1;
                else if(strcmp(linear_opt,'off'))
                        read_text=0;
                    end
                end
            case 'far_frr'
                linear_opt=varargin{i+1};
                if(strcmp(linear_opt,'on'))
                    far_frr_plot=1;
                else if(strcmp(linear_opt,'off'))
                        far_frr_plot=0;
                    end
                end
        end
    end
end
%-----------------done processing optional arguments----------------------%
no_of_users=maxu-minu+1;
user_count=0;
eer_mat=zeros(no_of_users,1);
fout=fopen(sprintf('%s\\Local_EER_N%d.txt',result_folder_name,n),'w');
for u=minu:maxu
    
    user_gres=[];
    user_fres=[];
    frr_far_mat=[];
    far_mat=[];
    frr_mat=[];
    
    for trial=1:no_of_trials
        if(read_text)
            match_file=sprintf('%s\\Result_U%d_T%d_Trial%d.txt',result_folder_name,u,n,trial);
            
            if(~exist(match_file,'file'))
                fprintf('File containing the results of matching not found');
                return;
            end
            
            gres=dlmread(match_file,'\n',[n+1,0,no_of_genuine_samples,0]);
            fres=dlmread(match_file,'\n',[no_of_genuine_samples+2,0,no_of_samples+1,0]);
        else
            match_file=sprintf('%s\\Match_U%d_Trial%d.mat',result_folder_name,u,trial);
            
            if(~exist(match_file,'file'))
                fprintf('File containing the results of matching not found');
                return;
            end
            match_struct=load(match_file);
            %delete(match_file);
            gres=match_struct.genuine_match;
            fres=match_struct.forgery_match;
        end
        user_gres=vertcat(user_gres,gres);
        user_fres=vertcat(user_fres,fres);
    end
    
    genuine_count=length(user_gres);
    forgery_count=length(user_fres);
    thr_count=0;
    for thr=min_thr:dthr:max_thr
        false_acceptance_count=length(find(user_fres>=thr));
        false_rejection_count=length(find(user_gres<thr));
        false_acceptance_rate=double(false_acceptance_count)/double(forgery_count)*100;
        false_rejection_rate=double(false_rejection_count)/double(genuine_count)*100;
        
        thr_count=thr_count+1;
        
        frr_far_mat(thr_count,1)=false_rejection_rate;
        frr_far_mat(thr_count,2)=false_acceptance_rate;
        far_mat(thr_count,2)=false_acceptance_rate;
        far_mat(thr_count,1)=thr;
        frr_mat(thr_count,2)=false_rejection_rate;
        frr_mat(thr_count,1)=thr;
    end
    
    %frr_mat=frr_mat
    %far_mat=far_mat
    %frr_far_mat=frr_far_mat
    
    %------------------ plotting FAR vs. FRR curve-------------------------%
    h=plot(frr_far_mat(:,1) ,frr_far_mat(:,2),'LineWidth',line_width,'Color','k');
    axis([xmin xmax ymin ymax]);
    grid on;
    hold on;
    x=1:100;
    xlabel('FAR(%)','FontSize',font_size);
    ylabel('FRR(%)','FontSize',font_size);
    [eer_x1,eer_y1,~,~] = intersections(x,x,frr_far_mat(:,1) ,frr_far_mat(:,2));
    no_of_elements=length(eer_x1);
    if(no_of_elements>1)
        eer_x1=eer_x1(no_of_elements);
        eer_y1=eer_y1(no_of_elements);
    end
    if(isempty(eer_x1))
        eer_x1=0;
    end
    if(isempty(eer_y1))
        eer_y1=0;
    end
    plot(eer_x1,eer_y1,'Marker','*','MarkerEdgeColor','r','MarkerSize',marker_size);
    %fprintf('User %d: EER_x=%f\tEER_y=%f\n',u,eer_x1,eer_y1);
    file_name= sprintf('Plots\\user_error_curve_U%d_N%d_T%d_%s_%s.jpg',u,n,no_of_trials,db,method);
    saveas(h,file_name);
    hold off;
    
    if(far_frr_plot)
        %---------------plotting FAR/FRR vs. Threshold curves-----------------%
        g=plot(frr_mat(:,1) ,frr_mat(:,2),'LineWidth',line_width,'Color',color1);
        grid on;
        hold on;
        plot(far_mat(:,1) ,far_mat(:,2),'LineWidth',line_width,'Color',color2);
        xlabel('Threshold(%)','FontSize',font_size);
        ylabel('FAR/FRR(%)','FontSize',font_size);
        legend('FRR','FAR');
        [eer_thr,eer_val,~,~] = intersections(frr_mat(:,1),frr_mat(:,2),far_mat(:,1),far_mat(:,2));
        no_of_elements=length(eer_thr);
        if(no_of_elements>1)
            eer_thr=eer_thr(no_of_elements);
            eer_val=eer_val(no_of_elements);
        end
        if(isempty(eer_thr))
            eer_thr=0;
        end
        if(isempty(eer_val))
            eer_val=0;
        end
        plot(eer_thr,eer_val,'Marker','.','MarkerEdgeColor','k','MarkerSize',marker_size);
        %fprintf('User %d: Point of EER=%f\tThreshold=%f\n',u,eer_val,eer_thr);
        file_name= sprintf('Plots\\user_FAR_FRR_plots_U%d_N%d_T%d_%s_%s.jpg',u,n,no_of_trials,db,method);
        saveas(g,file_name);
        hold off;
    end
    
    %-------------------------done plotting-------------------------------%
    fprintf('User level EER for user %d= %f\n',u,eer_x1);
    user_count=user_count+1;
    eer_mat(user_count,1)=eer_x1;
    %s=input('Press any key to continue.\n','s');
end
mean_eer=mean(eer_mat);
fprintf('Mean User level EER= %f\n',mean_eer);
fprintf(fout,'Mean EER= %f\n',mean_eer);
fclose(fout);
end

