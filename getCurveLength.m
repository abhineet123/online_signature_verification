function [ curve_length ] = getCurveLength(data)

% curve length is the sum of the euclidean distances between consecutive
% points

curve_length=0;
no_of_points=length(data);
if(no_of_points<1)
    return;
end

current_x=data(1,1);
current_y=data(1,2);

for i=1:no_of_points-1
    next_x=data(i+1,1);
    next_y=data(i+1,2);
    euc_dist=sqrt(((next_x-current_x).^2)+((next_y-current_y).^2));
    curve_length=curve_length+euc_dist;
    
    current_x=next_x;
    current_y=next_y;
end

end

