function y = getYGauss(s,t,c0,c1,mdata,dmean,dvar,dsize)
y=0;
for p=1:dsize(1)   
    for k=1:dsize(2)        
        y=y+GaussMF(s(p,k),t(p,k),mdata(p,k),dmean(p,k),dvar(p,k))*(c0+c1*mdata(p,k));
    end
end


