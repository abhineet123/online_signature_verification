function [] = produceRuleFigures( )
%UNTITLED Summary of this function goes here
%   Detailed explanation goes here
data=importdata('plot.txt');
plot(data(1:2,2),data(1:2,1),data(3:5,2),data(3:5,1),data(6:8,2),data(6:8,1),data(9:11,2),data(9:11,1),data(12:14,2),data(12:14,1),data(15:17,2),data(15:17,1),data(18:20,2),data(18:20,1),data(21:23,2),data(21:23,1),data(24:26,2),data(24:26,1),data(27:29,2),data(27:29,1),data(30:31,2),data(30:31,1));
legend('1','2','3','4','5','6','7','8','9','10','11');

end

