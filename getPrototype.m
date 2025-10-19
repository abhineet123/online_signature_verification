function [index] = getPrototype(u,trial)
 % obtains the prototype training sample as the one whose mean distance
 % from all the remaining training samples is minimum.
 
fprintf('\n getPrototype \n');
dist_mat=importdata(sprintf('Temp\\DTW_dist_U%d_Trial%d.txt',u,trial));
mean_dist=mean(dist_mat);
[~,index]=min(mean_dist);
dlmwrite(sprintf('Temp\\prototype_index_U%d_Trial%d.dat',u,trial),index);

end
