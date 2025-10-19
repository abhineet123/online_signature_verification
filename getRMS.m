function [rms] = getRMS(data)
%UNTITLED2 Summary of this function goes here
%   Detailed explanation goes here
sum_of_squares=0;
no_of_points=length(data);

if(no_of_points<1)
    error('Invalid data.');
end

for i=1:no_of_points
    current_data=data(i);
    sum_of_squares=sum_of_squares+(current_data.^2);
end

mean_sum_of_squares=sum_of_squares/no_of_points;
rms=sqrt(mean_sum_of_squares);

end

