function [matching_indexes,segment_match] = getMatchingIndexes(dtw_pairs,no_of_segments,partition_indexes)
% This function returns the starting signature indexe of the first segment 
% and ending index of the last segment that matches any particular segment
% of the prototype sample in 'matching_indexes'.It also returns the segment
% numbers of the first and last segments matching each segment of the
% prototype sample in 'segment_match'.


segment_match=zeros(no_of_segments,2);
matching_indexes=zeros(no_of_segments,2);
current_segment=0;
no_of_pairs=size(dtw_pairs,1);
for i=1:no_of_pairs
    segment1=dtw_pairs(i,1);
    if(segment1>no_of_segments)
        error('Inconsistency.\n');
    end
    segment2=dtw_pairs(i,2);
    if(segment1>current_segment)
        current_segment=segment1;
        segment_match(current_segment,1)=segment2;
        matching_indexes(current_segment,1)=partition_indexes(segment2,1);
    end
    if(current_segment>0)
        segment_match(current_segment,2)=segment2;
        matching_indexes(current_segment,2)=partition_indexes(segment2,2);
    end
end

% debugging code
if(0)
    dtw_pairs=dtw_pairs
    matching_indexes=matching_indexes
    segment_match=segment_match
    s=input('Press any key to continue.\n','s');
end
% debugging code

end

