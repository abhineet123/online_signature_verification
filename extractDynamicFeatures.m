function dynfeat=extractDynamicFeatures(data)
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
data=removeDuplicatePositionSamples(data);
dynfeat=[];

miscf=horzcat(mean(data(:,5:7),1),std(data(:,5:7),1));

t=max(data(:,3))-min(data(:,3));
td=getPenDownTime(data(:,3),data(:,4));
tdr=td/t;

ind=find(data(:,4));

dynfeat0=horzcat(miscf,t,td,tdr);
numstrokes=size(data,1)-size(ind,1)+1;

data=data(ind,:);
xmean=mean(data(:,1));
ymean=mean(data(:,2));

det=diff(data(:,1:3));
dist=sqrt(det(:,1).^2+det(:,2).^2);

distind=find(dist);
det=det(distind,:);
dist=dist(distind,:);

distmean=mean(dist);

vx=det(:,1)./det(:,3);
vy=det(:,2)./det(:,3);
v=sqrt(vx.*vx+vy.*vy);

vxmean=mean(vx);
vymean=mean(vy);
vxrms=sqrt(sum(vx.^2)/size(vx,1));
vyrms=sqrt(sum(vy.^2)/size(vy,1));
vxsd=std(vx);
vysd=std(vy);


vrms=sqrt(sum(v.^2)/size(v,1));
vdmin=vrms-min(v);
vdmax=max(v)-vrms;

nvxp=getNumPosVel(vx);
nvxn=size(vx,1)-nvxp;
nvyp=getNumPosVel(vy);
nvyn=size(vy,1)-nvyp;

dvx=diff(vx);
dvsize=size(dvx,1);

ax=dvx./det(1:dvsize,3);
dvy=diff(vy);
ay=dvy./det(1:dvsize,3);

axmean=mean(ax);
aymean=mean(ay);
axrms=sqrt(sum(ax.^2)/size(ax,1));
ayrms=sqrt(sum(ay.^2)/size(ay,1));
axsd=std(ax);
aysd=std(ay);

numSignChangesvx=getNumberOfSignChanges(vx);
numSignChangesvy=getNumberOfSignChanges(vy);
numSignChangesax=getNumberOfSignChanges(ax);
numSignChangesay=getNumberOfSignChanges(ay);
numSignChanges=horzcat(numSignChangesvx,numSignChangesvy,numSignChangesax,numSignChangesay);

ctheta=det(1:dvsize,1)./dist(1:dvsize);
stheta=det(1:dvsize,2)./dist(1:dvsize);

a=sqrt(ax.*ax+ay.*ay);
at=ax.*ctheta+ay.*stheta;
ac=ax.*stheta-ay.*ctheta;

arms=sqrt(sum(a.*a)/dvsize);
atrms=sqrt(sum(at.*at)/dvsize);
acrms=sqrt(sum(ac.*ac)/dvsize);

amax=max(a);

dynfeat1=horzcat(vrms,vdmin,vdmax,arms,atrms,acrms,amax);
dynfeat2=horzcat(xmean,ymean,vxmean,vymean,axmean,aymean,distmean,vxrms,vyrms,vxsd,vysd,axrms,ayrms,axsd,aysd,numstrokes,numSignChanges);
dynfeat3=horzcat(nvxp,nvxn,nvyp,nvyn);

dynfeat=horzcat(dynfeat,dynfeat0);
%dynfeat=horzcat(dynfeat,dynfeat1);
dynfeat=horzcat(dynfeat,dynfeat2);
dynfeat=horzcat(dynfeat,dynfeat3);

inf_mat=isinf(dynfeat);
inf_count=length(find(inf_mat>0));
nan_mat=isinf(dynfeat);
nan_count=length(find(nan_mat>0));
if(inf_count>0||nan_count>0)
    orig_data=orig_data
    dynfeat0=dynfeat0
    %dynfeat1=dynfeat1
    dynfeat2=dynfeat2
    dynfeat3=dynfeat3
end
end
