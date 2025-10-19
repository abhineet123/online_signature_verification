function [] = getCombinedPlot(data1,eer1,legend1,data2,eer2,legend2,varargin)
%UNTITLED Summary of this function goes here
%   Detailed explanation goes here
font_size=18;
marker_size=20;
line_width=2.0;
line_style1='-';
line_style2='--';
marker='.';
plot_title='';
color1='k';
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

h=figure;
axis([xmin xmax ymin ymax]);
xlabel('FAR(%)','FontSize',font_size);
ylabel('FRR(%)','FontSize',font_size);
grid on;
hold on;

%plot(data1(:,1) ,data1(:,2),'LineWidth',line_width,'Color',color1,'LineStyle',line_style1,'Marker',marker1);
%plot(data2(:,1) ,data2(:,2),'LineWidth',line_width,'Color',color1,'LineStyle',line_style2,'Marker',marker2);

plot(data1(:,1) ,data1(:,2),'LineWidth',line_width,'Color',color1,'LineStyle',line_style1);
plot(data2(:,1) ,data2(:,2),'LineWidth',line_width,'Color',color1,'LineStyle',line_style2);
legend(legend1,legend2);
title(plot_title,'FontSize',font_size);

plot(eer2,eer2,'Marker',marker,'MarkerEdgeColor','k','MarkerSize',marker_size);
plot(eer1,eer1,'Marker',marker,'MarkerEdgeColor','k','MarkerSize',marker_size);

file_name= sprintf('Plots\\combined_global_error_curve.jpg');
saveas(h,file_name);
hold off;



end

