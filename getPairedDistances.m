function [wv,mineu] = getPairedDistances(u,nop)
for p=1:nop
    data=importdata(sprintf('U%dP%dM.txt',u,p));
    dmax=max(data);
    dmin=min(data);
    dsize=size(data);
    eucdist=zeros(dsize(1),dsize(1));
    for i=1:dsize(1)
        data(i,:)=(data(i,:)-dmin)./(dmax-dmin);
    end
    %dlmwrite(sprintf('U%dNM.txt',u),data,'delimiter','\t','precision','%012.6f');
    for i=1:dsize(1)
        for j=1:dsize(1)
            if(i~=j)
                eucdist(j,i)=sqrt(sum((data(i,:)-data(j,:)).^2));
            end
        end
    end
    emean(p,:)=mean(eucdist).';
end
%eucdist=vertcat(eucdist,emean);
%dlmwrite(sprintf('EucDistU%dM.txt',u),eucdist,'delimiter','\t','precision','%012.6f');
emean2=mean(emean);
[~,mineu]=min(emean2);
wv=1./(1+emean);
end

