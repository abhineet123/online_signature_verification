function [] = getCombinedPlot3(file_name_template,varargin)
%UNTITLED Summary of this function goes here
%   Detailed explanation goes here

img_file_name= sprintf('%s.bmp',file_name_template);
data_file=sprintf('%s.txt',file_name_template);

data=importdata(data_file);
data_size=size(data,2);
data_x=data(:,1:2:end);
data_y=data(:,2:2:end);
plot_legend_file='plot_legend.txt';
plot_color_file='plot_color.txt';
plot_marker_file='plot_marker.txt';
plot_linestyle_file='plot_linestyle.txt';

plot_label_x='No. of Components';
plot_label_y='Classification Accuracy(%)';

line_style='-';
%line_style=importdata('plot_linestyle.txt');

font_size=18;
line_width=1.5;

plot_title='';

xmin=0;
xmax=200;
ymin=0;
ymax=100;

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
            case 'line_style'
                line_style=varargin{i+1};
            case 'line_width'
                line_width=varargin{i+1};
            case 'marker_size'
                marker_size=varargin{i+1};
            case 'font_size'
                font_size=varargin{i+1};
            case 'title'
                plot_title=varargin{i+1};
            case 'legend'
                plot_legend_file=varargin{i+1};
            case 'color'
                plot_color_file=varargin{i+1};
            case 'marker'
                plot_marker_file=varargin{i+1};
            case 'linestyle'
                plot_linestyle_file=varargin{i+1};
            case 'label_x'
                plot_label_x=varargin{i+1};
            case 'label_y'
                plot_label_y=varargin{i+1};
        end
    end
end
%-----------------done processing optional arguments----------------------%

plot_color=importdata(plot_color_file);
plot_marker=importdata(plot_marker_file);
plot_legend=importdata(plot_legend_file);
plot_linestyle=importdata(plot_linestyle_file);

data_x
data_y
plot_legend
plot_color
plot_marker

if(strcmp(plot_label_y,'time'))
    plot_label_y='Classification Time (seconds)';
else if(strcmp(plot_label_y,'accuracy'))
        plot_label_y='Classification Accuracy(%)';
    end
end

size(plot_legend,1)
size(plot_color,1)

plot_count=size(data_y,2);
data_dim=size(data_y,1);

if(size(plot_legend,1)<plot_count)
    error('Too few legend titles specified.');
end
if(size(plot_color,1)<plot_count)
    error('Too few plot colors specified.');
end
if(size(plot_marker,1)<plot_count)
    error('Too few plot markers specified.');
end
if(data_dim>length(data_x))
    error('Dimensions of y-axis data exceed those of x-axis data.');
end

h=figure;
%axis([xmin xmax ymin ymax]);
xlabel(plot_label_x,'FontSize',font_size);
ylabel(plot_label_y,'FontSize',font_size);
grid on;
hold on;
for i=1:plot_count
    current_marker=plot_marker{i};
    current_linestyle=plot_linestyle{i};
    plot(data_x(1:data_dim:i),data_y(:,i),'LineWidth',line_width,'Color',plot_color(i,:),'LineStyle',current_linestyle,'Marker',current_marker);
end
legend(plot_legend);
title(plot_title,'FontSize',12);


saveas(h,img_file_name);
hold off;

end

