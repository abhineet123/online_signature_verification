function mf= GaussMF( s,t,x,xm,xv )
num=1-s+(s.*s.*abs(x-xm));
den=1+t+(t.*t.*xv);
mf=exp(-num./den);
%mf=exp(-(abs(x-xm))/xv);
%mf=exp(-(abs(x-xm))/(xv+1));
end

