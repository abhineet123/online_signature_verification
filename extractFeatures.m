function [shape_features,dynamic_features] = extractFeatures( data )
% extracts the following features:
% 1. Shape based features: mean of x values, mean of y values, height and
% width
% 2.Dynamic features: mean velocity in x and y directions, mean
% acceleration in x and y directions, and mean of each of the
% remaining columns in the provided data.

% Note that out of the many available features these few have been
% especially chosen to ensure that their standard devaiation over all the
% training samples does not become zero for any segment.

ncol=size(data,2);
data_samples=size(data,1);

if(data_samples<=2)
    error('Too few samples for feature extraction.\n');
end

position_data=data(:,1:2);
xdata=data(:,1);
ydata=data(:,2);
time_data=data(:,3);
misc_data=data(:,5:ncol);

%------------- extracting shape features  ---------------------%

xmean=mean(xdata);
ymean=mean(ydata);
xmin=min(xdata);
ymin=min(ydata);
xmax=max(xdata);
ymax=max(ydata);
height=ymax-ymin;
width=xmax-xmin;
l=getCurveLength(position_data);

shape_features=horzcat(xmean,ymean,height,width,l);

%----------- done extracting shape features  -------------------%

%------------- extracting dynamic features  ---------------------%

time_taken=max(time_data)-min(time_data);
dt=diff(time_data);
time_samples=size(dt,1);
vx=diff(xdata)./dt;
vy=diff(ydata)./dt;
vxmean=mean(vx);
vymean=mean(vy);

ax=diff(vx)./dt(1:time_samples-1);
ay=diff(vy)./dt(1:time_samples-1);
axmean=mean(ax);
aymean=mean(ay);
miscf=mean(misc_data);

dynamic_features=horzcat(time_taken,vxmean,vymean,axmean,aymean,miscf);

%------------- done calculating dynamic features  ---------------------%

end

