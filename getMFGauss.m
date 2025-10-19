function mf= getMFGauss( mdata,s,t,dsize,dmean,dvar)
for p=1:dsize(1)
    for k=1:dsize(2)               
        x=mdata(p,k);
        xm=dmean(p,k);
        xv=dvar(p,k);        
        mf(p,k)=GaussMF(s(p,k),t(p,k),x,xm,xv);
    end
end
end

