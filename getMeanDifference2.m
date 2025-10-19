function mean_diff=getMeanDifference2(genuine_match,forgery_match)
%UNTITLED3 Summary of this function goes here
%   Detailed explanation goes here
no_of_genuine_samples=size(genuine_match,1);
no_of_forgery_samples=size(forgery_match,1);
genuine_match=sort(genuine_match,'descend');
forgery_match=sort(forgery_match,'descend');
if(no_of_genuine_samples>no_of_forgery_samples)
    genuine_match=genuine_match(1:no_of_forgery_samples,:);
else
    forgery_match=forgery_match(1:no_of_genuine_samples,:);
end
diff_array=genuine_match-forgery_match;
mean_diff=mean(diff_array);


end

