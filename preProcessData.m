function  [data] = preProcessData(data,diff_flag)
%This program normalizes the x and y coordinates and extracts x and y
%velocity and acceleration for each of the sampling points and writes them
%together with the other six features to files having
%the same name as the input file prefixed with N.
global maintain_ratio
plot_data=0;
data=removeDuplicateTimeSamples(data);
%delete(fname);
dmin=min(data);
dmax=max(data);
data(:,3)=data(:,3)-repmat(dmin(3),[size(data,1),1]);
%data(:,4)=[];
dsize=size(data);
xmax=1000;
ymax=xmax*double(dmax(2)-dmin(2))/double(dmax(1)-dmin(1));
if(plot_data)
    h=figure;
    plot(data(:,1), data(:,2));
    file_name= sprintf('Figures\\Original.jpg');
    saveas(h,file_name);
end
for i=1:dsize(1)
    if(maintain_ratio)
        data(i,1:2)=(data(i,1:2)-dmin(1:2))./(dmax(1:2)-dmin(1:2)).*[xmax,ymax];
    else
        data(i,1:2)=(data(i,1:2)-dmin(1:2))./(dmax(1:2)-dmin(1:2)).*1000;
    end
end
if(plot_data)
    h=figure;
    plot(data(:,1), data(:,2));
    file_name= sprintf('Figures\\Normalized_ratio_%d.jpg',maintain_ratio);
    saveas(h,file_name);
    s=input('Press any key to comntinue.\n','s');
end
if(diff_flag)
    det1=diff(data(:,1:3));
    
    ind= find(det1(:,3));
    det1=det1(ind,:);
    data=data(ind,:);
    
    det1(:,1)=det1(:,1)./det1(:,3);
    det1(:,2)=det1(:,2)./det1(:,3);
    det2=diff(det1(:,1:2));
    
    det1(size(det1,1),:)=[];
    
    det2(:,1)=det2(:,1)./det1(:,3);
    det2(:,2)=det2(:,2)./det1(:,3);
    
    data(size(data,1),:)=[];
    
    data(:,dsize(2)+1:dsize(2)+2)=det1(:,1:2);
    data(:,dsize(2)+3:dsize(2)+4)=det2;
    %data(:,dsize(2)+5)=det1(:,1)./det1(:,2);
    
end
end

