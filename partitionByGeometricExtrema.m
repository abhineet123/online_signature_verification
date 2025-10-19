function [ partition_indexes,no_of_segments ] = partitionByGeometricExtrema(data,min_seg_points)
%UNTITLED Summary of this function goes here
%   Detailed explanation goes here
%fprintf('\n partitionByGeometricExtrema \n');
min_diff=min_seg_points-1;
dsize=size(data,1);
%plot(data);
count=0;
last_index=1;
for i=2:dsize-1
    diff1=data(i)-data(i-1);
    diff2=data(i+1)-data(i);
    diff_prod=diff1*diff2;
    if(diff_prod<=0)
        if(i-last_index>=min_diff)
            count=count+1;
            temp_indexes(count,1)=last_index;
            temp_indexes(count,2)=i;
            last_index=i+1;
        end
    end
end
if(dsize-last_index>=min_diff)
    count=count+1;
     temp_indexes(count,1)=last_index;
    temp_indexes(count,2)=dsize;
else
    temp_indexes(count,2)=dsize;
end
no_of_segments=count;
partition_indexes=temp_indexes;
end

