function theta=convertToFourQuadrant(theta)
%UNTITLED2 Summary of this function goes here
%   Detailed explanation goes here
no_of_points=length(theta);
for i=1:no_of_points
    if(theta(i)<0)
        theta(i)=(2*pi)+theta(i);
    end
end

end

