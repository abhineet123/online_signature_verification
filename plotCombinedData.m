function [] = plotCombinedData(data1,legend1,data2,legend2,varargin)

font_size=18;
line_width=2;
line_color1='r';
line_color2='b';
marker_color1='g';
marker_color2='g';
marker_size=5;

%-------------------processing optional arguments-------------------------%

no_of_opt_args=length(varargin);
if (rem(no_of_opt_args,2)==1)
    error('Optional parameters need to be specified in pairs');
else
    for i=1:2:(no_of_opt_args-1)
        switch varargin{i}
            case 'line_color1'
                line_color1=varargin{i+1};
            case 'line_color2'
                line_color2=varargin{i+1};
            case 'line_width'
                line_width=varargin{i+1};
            case 'marker_size'
                marker_size=varargin{i+1};
            case 'font_size'
                font_size=varargin{i+1};
            case 'marker_color1'
                marker_color1=varargin{i+1};
            case 'marker_color2'
                marker_color2=varargin{i+1};
        end
    end
end
%-----------------done processing optional arguments----------------------%


h=figure;
%axis([xmin xmax ymin ymax]);
grid on;
hold on;
plot(data1(:,1),data1(:,2),'-rs','LineWidth',line_width,'Color',line_color1,'MarkerEdgeColor','k','MarkerFaceColor',marker_color1,'MarkerSize',marker_size);
plot(data2(:,1),data2(:,2),'-rs','LineWidth',line_width,'Color',line_color2,'MarkerEdgeColor','k','MarkerFaceColor',marker_color2,'MarkerSize',marker_size);

legend(legend1,legend2);
xlabel('min fraction','FontSize',font_size);
ylabel('User Dependent EER','FontSize',font_size);

file_name= sprintf('Plots\\combined_plot.jpg');
saveas(h,file_name);
hold off;

end

