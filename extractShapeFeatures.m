function shapefeat=extractShapeFeatures(data)
% 39: Height
% 40: Width
% 41: Height to width ratio
% 42: Length to width ratio
% 43: Left to right side ratio
% 44: Upper to lower side ratio
% 45-48: Direction Histogram
% 49-50: Difference between mean and minimum values of x and y coordinates

xmin=min(data(:,1));
ymin=min(data(:,2));
xmax=max(data(:,1));
ymax=max(data(:,2));
xmean=mean(data(:,1));
ymean=mean(data(:,2));

height=ymax-ymin;
width=xmax-xmin;
hw=height/width;
xcn=xmean-xmin;
ycn=ymean-ymin;

det=diff(data);

dist=sqrt(det(:,1).*det(:,1)+det(:,2).*det(:,2));
l=sum(dist);
distsize=size(dist);

xa=sum(data(1:distsize,1).*dist)/l;
ya=sum(data(1:distsize,2).*dist)/l;


lr=(xa-xmin)/(xmax-xa);
ul=(ymax-ya)/(ya-ymin);
lw=l/width;

theta=acos(det(:,1)./dist);
sk=getDirHistogram(theta);
shapefeat=horzcat(height,width,hw,lw,xcn,ycn,lr,ul,sk);
end

