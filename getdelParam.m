function [dels,delt]=getdelParam(s,t,x,xm,xv,y1,y2,yr)
epsS=1;
epsT=1;
mf=GaussMF(s,t,x,xm,xv);

num=1-2*s*abs(x-xm);
den=1+t+(t*t*xv);
f=num/den;
dels=-2*epsS*(y1-yr)*y2*mf*f;

num=(1-s+s*s*abs(x-xm))*(1+2*t*xv);
den=(1+t+(t*t*xv))^2;
f=num/den;
delt=-2*epsT*(y1-yr)*y2*mf*f;

end

