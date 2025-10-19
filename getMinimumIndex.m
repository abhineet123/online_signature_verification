function [ min_row,min_col ] = getMinimumIndex( mat,i,j )
%UNTITLED2 Summary of this function goes here
%   Detailed explanation goes here
if(mat(i-1,j-1)<mat(i-1,j))
    if(mat(i-1,j-1)<mat(i,j-1))
        min_row=i-1;
        min_col=j-1;
    else
        min_row=i;
        min_col=j-1;
    end
else if(mat(i-1,j)<mat(i,j-1))
        min_row=i-1;
        min_col=j;
    else
        min_row=i;
        min_col=j-1;
    end
end

end

