function [] = testSignatureMean(u,nop,n)
fout=fopen(sprintf('AU%dN%dT%dM.txt',u,nop,n),'w');
for s=1:40
    count=0;
    fname=sprintf('Temp\\MFU%dS%dM.txt',u,s);
    mdata=importdata(fname);
    dsize=size(mdata);
    for p=1:dsize(1)
        tdata=importdata(sprintf('Temp\\MFU%dP%dM.txt',u,p));
        tmin=min(tdata);
        tmax=max(tdata);
        for k=1:dsize(2)
            if((mdata(p,k)>=tmin(k))&&(mdata(p,k)<=tmax(k)))
                count=count+1;
            end
        end
        clear tdata;
    end
    pm=(count/(dsize(1)*dsize(2)))*100;
    fprintf(fout,'%f\n',pm);
    if((s==n)||(s==20))
        fprintf(fout,'\n');
    end
    clear mdata;
end
%delete(sprintf('MFU%dP*.txt',u));
fclose(fout);
end

