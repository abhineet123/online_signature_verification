function mean_diff=getMeanDifference(mat1,mat2)
% obtains the arithmetic mean of the difference between each item of mat1
% and all the items of mat2.

count1=length(mat1);
count2=length(mat2);
diff_count=0;
total_diff=0;
for i=1:count1
    for j=1:count2
        diff=mat1(i)-mat2(j); 
        diff_count=diff_count+1;
        diff_mat(diff_count)=diff;
    end
end
mean_diff=mean(diff_mat);

end

