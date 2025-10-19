function sk=getDirHistogram(data)
sk=zeros(1,4);
data_diff=diff(data);
dx=data_diff(:,1);
dy=data_diff(:,2);
theta=atan2(dy,dx);
theta=convertToFourQuadrant(theta);
tsize=size(theta,1);
for i=1:4
    for j=1:tsize
        if((theta(j)>(i-1)*pi/2)&&(theta(j)<=i*pi/2))
            sk(1,i)=sk(1,i)+1;
        end
    end
    sk(1,i)=sk(1,i)/tsize;
end
end

