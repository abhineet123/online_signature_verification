function n=getNumPosVel(v)
n=0;
for i=1:size(v,1)
    if(v(i)>0)
        n=n+1;
    end
end
end

