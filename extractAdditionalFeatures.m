function [shape_features,dynamic_features] = extractAdditionalFeatures(data,extract_den,extract_simple)
% extracts the following features:
% 1. Shape based features: mean of x values, mean of y values, height and
% width
% 2.Dynamic features: mean velocity in x and y directions, mean
% acceleration in x and y directions, and mean of each of the
% remaining columns in the provided data.

% Note that out of the many available features these few have been
% especially chosen to ensure that their standard devaiation over all the
% training samples does not become zero for any segment.

use_old=0;

position_data=data(:,1:2);
xdata=data(:,1);
ydata=data(:,2);
time_data=data(:,3);
data_samples=size(data,1);

if(data_samples<=2)
    error('Too few samples.');
end

%------------- extracting shape features  ---------------------%

xmean=mean(xdata);
ymean=mean(ydata);
xmin=min(xdata);
ymin=min(ydata);
xmax=max(xdata);
ymax=max(ydata);

xcn=xmean-xmin;
ycn=ymean-ymin;

sk=getDirHistogram(position_data);

shape_features=horzcat(xcn,ycn,sk);
height=ymax-ymin;
width=xmax-xmin;
l=getCurveLength(position_data);

if(extract_den)
    if(width==0)
        error('Zero width encountered.');
    end
    hw=height/width;
    lw=l/width;
    
    xa=xmean;
    ya=ymean;
    %[xa,ya]=getCentroid(data);
    if((xmax-xa==0)||(ya-ymin==0))
        error('Zero denominator encountered.');
    end
    lr=(xa-xmin)/(xmax-xa);
    ul=(ymax-ya)/(ya-ymin);
    
    shape_features=horzcat(shape_features,hw,lw,lr,ul);
end

if(extract_simple)
    shape_features=horzcat(shape_features,xmean,ymean,height,width,l);
end


%----------- done extracting shape features  -------------------%


%------------- extracting dynamic features  ---------------------%

time_taken=max(time_data)-min(time_data);
pen_down_data=data(:,4);
[~,td]=getPenDownTime(time_data,pen_down_data);
if(td==0)
    error('Obtained zero pen down time');
end

% removing x, y ant timestamp points where the pen down status is 0
xdata=xdata(find(pen_down_data));
ydata=ydata(find(pen_down_data));
time_data=time_data(find(pen_down_data));

if(time_taken==0)
    error('Obtained zero time taken');
end

tdr=td/time_taken;
dt=diff(time_data);
time_samples=size(dt,1);
vx=diff(xdata)./dt;
vy=diff(ydata)./dt;
v=sqrt((vx.^2)+(vy.^2));
theta=atan2(vy,vx);
theta_diff=diff(theta);

vmin=min(v);
vmax=max(v);
vrms=getRMS(v);

vrms_min=vrms-vmin;
vmax_rms=vmax-vrms;

vxp=length(find(vx>0));
vxn=length(find(vx<0));
vyp=length(find(vy>0));
vyn=length(find(vy<0));

ax=diff(vx)./dt(1:time_samples-1);
ay=diff(vy)./dt(1:time_samples-1);
atan=diff(v)./dt(1:time_samples-1);
acent=v(1:length(theta_diff)).*theta_diff;

a=sqrt((ax.^2)+(ay.^2));

if(use_old)
    atheta=atan2(ay,ax);
    vtheta=atan2(vy(1:time_samples-1),vx(1:time_samples-1));
    theta=atheta-vtheta;
    acent=a.*abs(sin(theta));
    atan=a.*abs(cos(theta));
end

acentrms=getRMS(acent);
atanrms=getRMS(atan);
%[acent,atan]=resolveAcceleration(ax,ay,vx,vy);

arms=getRMS(a);
amax=max(a);
dynamic_features=horzcat(time_taken,td,tdr,vrms,vrms_min,vmax_rms,vxp,vxn,vyp,vyn,arms,acentrms,atanrms,amax);

%------------- done calculating dynamic features  ---------------------%

end



