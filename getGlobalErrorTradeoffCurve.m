function [plot_data,overall_eer] = getGlobalErrorTradeoffCurve(minu,maxu,n,no_of_samples,result_folder_name,no_of_trials,db,min_thr,max_thr,dthr,varargin)
% creates a plot of FAR vs FRR for different values of threshold varying
% from min_thr to max_thr in steps of dthr. Also finds the point of EER
% (where FAR=FRR).


read_text=1;
no_of_genuine_samples=20;
method='dtw';

font_size=18;
marker_size=20;
line_width=1.8;
dist_ratio=1.2;
line_style='-';
show_text=0;
plot_line=0;
xmin=0;
xmax=100;
ymin=0;
ymax=100;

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
            case 'read_text'
                linear_opt=varargin{i+1};
                if(strcmp(linear_opt,'on'))
                    read_text=1;
                else if(strcmp(linear_opt,'off'))
                        read_text=0;
                    end
                end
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
            case 'plot'
                linear_opt=varargin{i+1};
                if(strcmp(linear_opt,'on'))
                    plot_flag=1;
                else if(strcmp(linear_opt,'off'))
                        plot_flag=0;
                    end
                end
            case 'line_style'
                line_style=varargin{i+1};
            case 'line_width'
                line_width=varargin{i+1};            
            case 'marker_size'
                marker_size=varargin{i+1};
            case 'font_size'
                font_size=varargin{i+1};
        end
    end
end
%-----------------done processing optional arguments----------------------%

gres_global=[];
fres_global=[];
fout=fopen(sprintf('%s\\Global_EER_N%d.txt',result_folder_name,n),'w');
for u=minu:maxu
    for trial=1:no_of_trials
        %fprintf('u=%d trial=%d\n',u,trial);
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
        gres_global=vertcat(gres_global,gres);
        fres_global=vertcat(fres_global,fres);
    end
end

genuine_count=size(gres_global,1);
forgery_count=size(fres_global,1);

plot_count=0;
for thr=min_thr:dthr:max_thr
    false_rejections=length(find(gres_global<thr));
    false_acceptances=length(find(fres_global>=thr));
    far=false_acceptances/forgery_count*100;
    frr=false_rejections/genuine_count*100;
    plot_count=plot_count+1;
    plot_data(plot_count,1)=far;
    plot_data(plot_count,2)=frr;
end

h=plot(plot_data(:,1) ,plot_data(:,2),'LineWidth',line_width,'Color','k','LineStyle',line_style);
axis([xmin xmax ymin ymax]);
grid on;
hold on;
x=1:100;
y=x;
if(plot_line)
    plot(x,y);
end
xlabel('FAR(%)','FontSize',font_size);
ylabel('FRR(%)','FontSize',font_size);
[x0,y0,~,~] = intersections(x,y,plot_data(:,1) ,plot_data(:,2));
if(x0~=y0)
    error('Inconsistent EER point.');
else
    overall_eer=x0;
end
plot(x0,y0,'Marker','.','MarkerEdgeColor','r','MarkerSize',marker_size);
if(show_text)
    text_x=x0*dist_ratio;
    text_y=y0*dist_ratio;
    text(text_x,text_y,'EER');
    %annotation('arrow',[text_x/100 x0/100],[text_y/100 y0/100]);
end
file_name= sprintf('Plots\\global_error_curve_%d_%d_N%d_T%d_%s_%s.jpg',minu,maxu,n,no_of_trials,db,method);
saveas(h,file_name);
hold off;
fprintf('Global EER=%f\n',overall_eer);
fprintf(fout,'Global EER= %f\n',overall_eer);
fclose(fout);
end

