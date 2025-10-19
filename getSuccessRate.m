function [] = getSuccessRate(nop,n,minu,maxu)
tmin=0;
tmean=0;
tmax=0;
fout=fopen(sprintf('SuccessRateN%dT%d.txt',nop,n),'w');
fprintf(fout,'          Minimum   Mean    Maximum\n');
for u=minu:maxu
    cmin=0;
    cmean=0;
    cmax=0;
    fname=sprintf('AU%dN%dT%dM.txt',u,nop,n);
    gres=dlmread(fname,'\n',[n+1,0,20,0]);
    fres=dlmread(fname,'\n',[22,0,41,0]);
    gmin=min(gres);
    gmean=mean(gres);
    gmax=max(gres);
    dsize=size(fres);
    for k=1:dsize(1)
        if(fres(k)<gmin)
            cmin=cmin+1;
        end
        if(fres(k)<gmean)
            cmean=cmean+1;
        end
        if(fres(k)<gmax)
            cmax=cmax+1;
        end
    end
    pmin=(cmin/dsize(1))*100;
    pmean=(cmean/dsize(1))*100;
    pmax=(cmax/dsize(1))*100;
    tmin=tmin+pmin;
    tmean=tmean+pmean;
    tmax=tmax+pmax;    
    fprintf(fout,'User %2d:  %7.3f  %7.3f  %7.3f\n',u,pmin,pmean,pmax);
end
tmin=tmin/(maxu-minu+1);
tmean=tmean/(maxu-minu+1);
tmax=tmax/(maxu-minu+1);
fprintf(fout,'Average:  %7.3f  %7.3f  %7.3f\n',tmin,tmean,tmax);
fclose(fout);
end