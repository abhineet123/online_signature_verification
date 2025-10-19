function [ partition_indexes ] = partitionByTime(no_of_samples,no_of_segments)
%UNTITLED Summary of this function goes here
%   Detailed explanation goes here
partition_indexes=zeros(no_of_segments,2);
diff=floor(no_of_samples/no_of_segments);
rem=mod(no_of_samples,no_of_segments);
last_index=1;
for i=1:no_of_segments
    partition_indexes(i,1)=last_index;
    if(i<=rem)
        segment_size=diff+1;
    else
        segment_size=diff;
    end
    partition_indexes(i,2)=last_index+segment_size-1;
    last_index=last_index+segment_size;
end
        

end

