function [] = plotSegments( u,s,data,partition_indexes,dataset )
%UNTITLED2 Summary of this function goes here
%   Detailed explanation goes here
fprintf('Saving figures for user %d sample %d....\n',u,s);
h=figure('Visible','off');
plot(data(:,1),data(:,2));
saveas(h,sprintf('Figures\\%s_U%dS%d.jpg',dataset,u,s));
no_of_segments=size(partition_indexes,1);
ncol=3;
nrow=ceil(no_of_segments/ncol);

h=figure('Visible','off');
for i=1:no_of_segments
    seg_data=data(partition_indexes(i,1):partition_indexes(i,2),:);
    subplot(nrow,ncol,i);
    %figure;
    plot(seg_data(:,1),seg_data(:,2));
    
end
file_name= sprintf('Figures\\%s_U%dS%dSegments.jpg',dataset,u,s);
saveas(h,file_name);
%print(h,'-djpeg',file_name);
close all;
%s=input('Press any key to continue.\n','s');
fprintf('Done\n');
end

