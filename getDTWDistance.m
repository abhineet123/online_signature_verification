function [ dtw_dist ] = getDTWDistance( str1,str2 )
% returns the distance between two strings of possibly different lengths by
% finding the best DTW match between the individual points in the two
% strings.

%fprintf('\n getDTWDistance \n');
cost_method='euclidean';
dim=size(str1,2);
if(dim~=size(str2,2))
    fprintf('Incompatible dimensions.\n');
    dtw_dist=-1;
    return;
end
length_str1=size(str1,1);
length_str2=size(str2,1);
index1=1:length_str1;
index2=1:length_str2;
index1=repmat(index1',1,2);
index2=repmat(index2',1,2);
[~,dtw_dist]=getOptimalWarpingPath(str1,index1,str2,index2,cost_method);
end

