function [final_str] = equalizeNumberOfPoints( str1,str2 )
% equalizes the number of points in the given two strings by increasing the
% number of points in the shorter string using cubic spline interpolation.

no_of_points1=size(str1,1);
no_of_points2=size(str2,1);
ind2=1:no_of_points2;
ratio=(no_of_points2-1)/(no_of_points1-1);
new_ind=1:ratio:no_of_points2;
dim=size(str2,2);
for i=1:dim
    final_str(:,i)=spline(ind2,str2(:,i),new_ind);
end
final_no_of_points=size(final_str,1);
if(0)
    fprintf('no_of_points1=%d no_of_points2=%d final_no_of_points=%d\n',no_of_points1,no_of_points2,final_no_of_points);
    subplot(2,1,1)
    plot(str2(:,1),str2(:,2));
    
    subplot(2,1,2)
    plot(final_str(:,1),final_str(:,2));
    %s=input('Press any key to continue.\n','s');
end


end

