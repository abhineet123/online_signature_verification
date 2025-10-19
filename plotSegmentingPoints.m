function [] = plotSegmentingPoints( u,s,data,partition_indexes,dataset)
%UNTITLED Summary of this function goes here
%   Detailed explanation goes here
fprintf('Saving figures for user %d sample %d....\n',u,s);

marker_size=12;
line_width=1;
font_size=18;

if(~exist('Figures','dir'))
    mkdir('Figures');
end

h=figure('Visible','on');
no_of_segments=size(partition_indexes,1);
%fprintf('no_of_segments=%d no_of_points=%d\n',no_of_segments,no_of_points);
file_name= sprintf('Figures\\%s_U%dS%dSegments.jpg',dataset,u,s);
plot_color=zeros(2,3);
plot_color(1,1)=1; % red (1 0 0)
plot_color(2,2)=1; % green (0 1 0)
col_id=0;
hold on;
for i=1:no_of_segments
    start_index=partition_indexes(i,1);
    end_index=partition_indexes(i,2);
    if(i>1)
        start_index=start_index-1;
    end    
    seg_x=data(partition_indexes(i,2),1);
    seg_y=data(partition_indexes(i,2),2);
    seg_data=data(start_index:end_index,:);
    plot(seg_data(:,1),seg_data(:,2),'LineWidth',line_width,'Color',plot_color(col_id+1,:));
    col_id=1-col_id;
    plot(seg_x,seg_y,'Marker','*','MarkerEdgeColor','k','MarkerSize',marker_size);
    %figure;    
end
plot_title=sprintf('Number of Segments = %d',no_of_segments);
title(plot_title,'FontSize',font_size,'FontWeight','bold');
saveas(h,file_name);
%close all;
%s=input('Press any key to continue.\n','s'); 
end

