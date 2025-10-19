function [ data ] = removeDuplicateTimeSamples( data )
%UNTITLED Summary of this function goes here
%   Detailed explanation goes here
no_of_samples=size(data,1);
i=2;
while(i<=no_of_samples)
    if(data(i,3)==data(i-1,3))
        data(i,:)=[];
        no_of_samples=no_of_samples-1;
        i=i-1;
    end  
    i=i+1;   
end
end

