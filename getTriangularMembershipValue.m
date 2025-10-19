function [mf] = getTriangularMembershipValue( x,a,b,c )
% returns the memvbership value of the given data item (x) in a triangular
% membership function defined by the given parameters( a, b and c). The
% function gives:
% 1. 0 for x>=a
% 2. linearly increasing value between 0 and 1 for a>x>b
% 3. 1 for x=b
% 4.  linearly decreasing value between 1 and 0 for b>x>c
% 5. 0 for x<=c

mf=0;
if(isinf(a)&&(x>b))
    mf=1;
    return;
end
if(isinf(-c)&&(x<b))
    mf=1;
    return;
end
if(x==b)
    mf=1;
    return;
end
if((x>=a)||(x<=c))
    mf=0;
    return;
end
if((x<a)&&(x>b))
    mf=(a-x)/(a-b);
    return;
end
if((x<b)&&(x>c))
    mf=(x-c)/(b-c);
    return;
end

end

