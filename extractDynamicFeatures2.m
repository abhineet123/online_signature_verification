function dynfeat=extractDynamicFeatures2(data)
% 1-5: Mean of x, y, pressure, azimuth and altitude.
% 6-8: Standard deviation of pressure, azimuth and altitude.
% 9: Total signature time
% 10: Pen down time
% 11: Pen down time to total time ratio
% 12: RMS speed
% 13-14: Difference between RMS and minimum and maximum speeds
% 15-18: Number of values of positive and negative x and y velocities
% 19-21: RMS values of overall, centripetal and tangential accelerations
% 22: Maximum acceleration
% 23: Number of Strokes
% 24-27: Mean values of velocities and accelerations in the x and y directions.
% 28-31: RMS values of velocities and accelerations in the x and y directions.
% 32: Mean of distances between consecutive points
% 33-36: Number of sign changes in velocities and accelerations in x and y directions.
% 37-38: Standard deviations of x and y accelerations.

%data(:,4)=[];
orig_data=data;
miscf=horzcat(mean(data(:,5:7),1),std(data(:,5:7),1));

t=max(data(:,3))-min(data(:,3));

xmean=mean(data(:,1));
ymean=mean(data(:,2));

det=diff(data(:,1:3));
vx=det(:,1);
vy=det(:,2);
vxmean=mean(vx);
vymean=mean(vy);
ax=diff(vx);
ay=diff(vy);

axmean=mean(ax);
aymean=mean(ay);

dynfeat=horzcat(t,xmean,ymean,vxmean,vymean,axmean,aymean,miscf);


inf_mat=isinf(dynfeat);
inf_count=length(find(inf_mat>0));
nan_mat=isinf(dynfeat);
nan_count=length(find(nan_mat>0));
if(inf_count>0||nan_count>0)
    orig_data=orig_data
    dynfeat=dynfeat
end
end
