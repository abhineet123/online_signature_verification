function [ s,t ] = GlobalTrainParam(s,t,c0,c1,yr,dmean,dvar,dsize,u,n)
%Trains the parameters using global gradient descent learning method
y=0;
eps=0.0001;
alpha=0.9;
gamma=0.0001;
ds=zeros(dsize);
dt=zeros(dsize);
y1=zeros(1,n);
flag=1;
for sam=1:n
    mdata(:,:,sam)=importdata(sprintf('PU%dS%dM.txt',u,sam));
end
while(flag)
    for sam=1:n
        y1(sam)=getYGauss(s,t,c0,c1,mdata(:,:,sam),dmean,dvar,dsize);
    end
    if(y>=min(y1))
        %fprintf('\nHere we go !  y=%012.7f ymin=%012.7f \n\n',y,min(y1));
        s=s-ds;
        t=t-dt;
        break;
    end
    for p=1:dsize(1)
        for k=1:dsize(2)
            xm=dmean(p,k);
            xv=dvar(p,k);
            dslsum=0;
            dtlsum=0;
            udata=importdata(sprintf('U%dP%dM.txt',u,1));
            for sam=1:n
                x=udata(sam,k);
                y2=c0+c1*x;
                [dsl,dtl]=getdelParam(s(p,k),t(p,k),x,xm,xv,y1(sam),y2,yr);
                dslsum=dslsum+dsl;
                dtlsum=dtlsum+dtl;
            end
            ds(p,k)=dslsum+alpha*ds(p,k)-gamma*s(p,k);
            dt(p,k)=dtlsum+alpha*dt(p,k)-gamma*t(p,k);
        end
    end
    s=s+ds;
    t=t+dt;
    y=min(y1);
    %fprintf('\nymin=%012.7f ymean=%012.7f ymax=%012.7f',y,mean(y1),max(y1));
    if(abs(yr-y)<=eps)
        break;
    end
end
end

