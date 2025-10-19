function [sn,tn]=updateParam(s,t,x,xm,xv,y1,y2,yr,epsS,epsT)
mf=GaussMF(s,t,x,xm,xv);

num=1-2*s*abs(x-xm);
den=1+t+(t*t*xv);
f=num/den;
del=2*(y1-yr)*y2*mf*f;
sn=s-epsS*del;

num=(1-s+s*s*abs(x-xm))*(1+2*t*xv);
den=(1+t+(t*t*xv))^2;
f=num/den;
del=2*(y1-yr)*y2*mf*f;
tn=t-epsT*del;

end

