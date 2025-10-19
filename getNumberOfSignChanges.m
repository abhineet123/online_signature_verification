function numSignChanges=getNumberOfSignChanges(data)
numSignChanges=0;
dsize=size(data);
for i=1:dsize(1)-1
    if(data(i)*data(i+1)<0)
       numSignChanges=numSignChanges+1;
    end
end
end

