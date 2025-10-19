function [] = getCombinedPlot2(data_1_1,data_1_2,eer_1_1,eer_1_2,legend_1,data_2_1,data_2_2,eer_2_1,eer_2_2,legend_2,ext_1, ext_2,varargin)
%UNTITLED Summary of this function goes here
%   Detailed explanation goes here
font_size=18;
marker_size=20;
line_width=1.8;
line_style1='-';
line_style2='--';
marker='.';
plot_title='';
color1='r';
color2='b';

xmin=0;
xmax=30;
ymin=0;
ymax=30;

%-------------------processing optional arguments-------------------------%

no_of_opt_args=length(varargin);
if (rem(no_of_opt_args,2)==1)
    error('Optional parameters need to be specified in pairs');
else
    for i=1:2:(no_of_opt_args-1)
        switch varargin{i}
            case 'xmax'
                xmax=varargin{i+1};
            case 'ymax'
                ymax=varargin{i+1};
            case 'line_style1'
                line_style1=varargin{i+1};
            case 'line_style2'
                line_style2=varargin{i+1};
            case 'line_width'
                line_width=varargin{i+1};
            case 'marker_size'
                marker_size=varargin{i+1};
            case 'font_size'
                font_size=varargin{i+1};
            case 'marker'
                marker=varargin{i+1};
            case 'plot_title'
                plot_title=varargin{i+1};
        end
    end
end
%-----------------done processing optional arguments----------------------%

legend_1_1=sprintf('%s : %s',legend_1,ext_1);
legend_1_2=sprintf('%s : %s',legend_1,ext_2);
legend_2_1=sprintf('%s : %s',legend_2,ext_1);
legend_2_2=sprintf('%s : %s',legend_2,ext_2);

h=figure;
axis([xmin xmax ymin ymax]);
xlabel('FAR(%)','FontSize',font_size);
ylabel('FRR(%)','FontSize',font_size);
grid on;
hold on;
plot(data_1_1(:,1) ,data_1_1(:,2),'LineWidth',line_width,'Color',color1,'LineStyle',line_style1);
plot(data_1_2(:,1) ,data_1_2(:,2),'LineWidth',line_width,'Color',color1,'LineStyle',line_style2);

plot(data_2_1(:,1) ,data_2_1(:,2),'LineWidth',line_width,'Color',color2,'LineStyle',line_style1);
plot(data_2_2(:,1) ,data_2_2(:,2),'LineWidth',line_width,'Color',color2,'LineStyle',line_style2);

legend(legend_1_1,legend_1_2,legend_2_1,legend_2_2);
title(plot_title,'FontSize',font_size);

plot(eer_1_1,eer_1_1,'Marker',marker,'MarkerEdgeColor','k','MarkerSize',marker_size);
plot(eer_1_2,eer_1_2,'Marker',marker,'MarkerEdgeColor','k','MarkerSize',marker_size);
plot(eer_2_1,eer_2_1,'Marker',marker,'MarkerEdgeColor','k','MarkerSize',marker_size);
plot(eer_2_2,eer_2_2,'Marker',marker,'MarkerEdgeColor','k','MarkerSize',marker_size);

file_name= sprintf('Plots\\combined_global_error_curve2.jpg');
saveas(h,file_name);
hold off;



end

