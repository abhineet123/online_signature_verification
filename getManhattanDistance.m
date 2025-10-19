function [ manhattan_dist ] = getManhattanDistance( str1,str2 )
% returns the Manhattan distance between the two strings that must be of
% the same length.

dsize=size(str1);
if(dsize~=size(str2))
    fprintf('Incompatible strings.\n');
    manhattan_dist=-1;
    return;
end
manhattan_dist=0;
for i=1:dsize(1)
    temp_dist=0;
    for j=1:dsize(2)
        temp_dist=temp_dist+abs(str1(i,j)-str2(i,j));
    end
    manhattan_dist=euc_dist+temp_dist;
end
manhattan_dist=manhattan_dist/dsize(1);

end


