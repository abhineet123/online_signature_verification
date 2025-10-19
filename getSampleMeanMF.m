function [] = getSampleMeanMF(u,n)
inits=0.1;
initt=1.4;
yr=1;
c1=0;
fmean=sprintf('Temp\\PMU%d.txt',u);
fvar=sprintf('Temp\\PVU%d.txt',u);
dmean=importdata(fmean);
dvar=importdata(fvar);
dsize=size(dmean);
c0=1/(dsize(1)*dsize(2));
s=repmat(inits,dsize);
t=repmat(initt,dsize);
%[s,t]=GlobalTrainParam(s,t,c0,c1,yr,dmean,dvar,dsize,u,n);
%Uncomment the above line to train the parameters using global gradient
%descent learning technique(Takes a lot of time and causes only a slight improvement in the results.)
for sam=1:40
    fname=sprintf('Temp\\PU%dS%dM.txt',u,sam);
    mdata=importdata(fname);
    %delete(fname);
    mf=getMFGauss(mdata,s,t,dsize,dmean,dvar);
    dlmwrite(sprintf('Temp\\MFU%dS%dM.txt',u,sam),mf,'delimiter',' ','precision','%08.6f');
    if(sam<=n)
        for p=1:dsize(1)
            dlmwrite(sprintf('Temp\\MFU%dP%dM.txt',u,p),mf(p,:),'-append','delimiter',' ','precision','%08.6f');
        end
    end
    clear mdata;
end
end

