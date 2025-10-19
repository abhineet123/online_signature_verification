function [exists_flag] = isExistingIndex(index,index_array)
%UNTITLED2 Summary of this function goes here
%   Detailed explanation goes here
no_of_values=length(index);
no_of_indexes=size(index_array,1);
%s=input('Press any key to continue\n','s');
for i=1:no_of_indexes
    index_is_present=1;
    for j=1:no_of_values
        value_is_present=0;
        for k=1:no_of_values
            if(index(j)==index_array(i,k))
                value_is_present=1;
                break;
            end
        end
        if(~value_is_present)
            index_is_present=0;
            break;
        end
    end
    if(index_is_present)
        exists_flag=1;
        return;
    end
end
exists_flag=0;
end

