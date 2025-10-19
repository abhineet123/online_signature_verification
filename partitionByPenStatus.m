function [ partition_indexes,no_of_segments ] = partitionByPenStatus(data,min_seg_points )
%UNTITLED Summary of this function goes here
%   Detailed explanation goes here
%plot(data);
%fprintf('\n partitionByPenStatus \n');
min_diff=min_seg_points-1;
dsize=size(data,1);
count=0;
last_index=1;
for i=1:dsize
    if(data(i)==0)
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

