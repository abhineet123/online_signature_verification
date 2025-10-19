function [cent_x, cent_y] = getCentroid(data)
%UNTITLED Summary of this function goes here
%   Detailed explanation goes here
xdata=data(:,1);
ydata=data(:,2);
no_of_points=size(data,1);

shape_area=0;
x_sum=0;
y_sum=0;
for i=1:no_of_points-1
    term_product=(xdata(i)*ydata(i+1))-(xdata(i+1)*ydata(i));
    shape_area=shape_area+term_product;
    term_sum_x=xdata(i)+xdata(i+1);
    term_sum_y=ydata(i)+ydata(i+1);
    x_sum=x_sum+(term_sum_x*term_product);
    y_sum=y_sum+(term_sum_y*term_product);
end
shape_area=0.5*abs(shape_area);
cent_x=double(term_sum_x)/(double(shape_area)*6);
cent_y=double(term_sum_y)/(double(shape_area)*6);
end

