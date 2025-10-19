function [matching_imdexes,no_of_matches]=getIndexesOfOccurence(dtw_pairs,i)
% returns all the values in the second column of 'dtw_pairs' such that the
% corresponding value of the first column matches the specified index 'i'
% It can be used to get a list of all segments of a sample that match with
% a particular segment of the prototype sample.

no_of_pairs=size(dtw_pairs,1);
no_of_matches=0;
for j=1:no_of_pairs
    if(dtw_pairs(j,1)==i)
        no_of_matches=no_of_matches+1;
        matching_imdexes(no_of_matches)=dtw_pairs(j,2);
    end
end
end

