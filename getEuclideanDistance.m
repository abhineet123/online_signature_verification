function [ total_dist ] = getEuclideanDistance( str1,str2 )
% returns the Euclidean distance between the two strings that must be of
% the same length.

%fprintf('\n getEuclideanDistance \n');
dsize=size(str1);
if(dsize~=size(str2))
    fprintf('Incompatible strings.\n');
    total_dist=-1;
    return;
end

euc_dist=0;
det1_dist=0;
det2_dist=0;

no_of_dim=dsize(2);

%getting euclidean distance
no_of_elements=dsize(1);
if(no_of_elements>0)
    for i=1:no_of_elements
        temp_dist=0;
        for j=1:no_of_dim
            temp_dist=temp_dist+(str1(i,j)-str2(i,j))^2;
        end
        euc_dist=euc_dist+sqrt(temp_dist);
    end
    euc_dist=euc_dist/no_of_elements;
end
total_dist=euc_dist;
return;
%getting distance of first derivative
if(no_of_elements>1&&0)
    %fprintf('\nHere we are !!\n');
    det11=diff(str1);
    det12=diff(str2);
    det1_count=size(det11,1);
    if(det1_count>0)
        for i=1:det1_count
            temp_det1_dist=0;
            for j=1:no_of_dim
                temp_det1_dist=temp_det1_dist+(det11(i,j)-det12(i,j))^2;
            end
            det1_dist=det1_dist+sqrt(temp_det1_dist);
        end
        det1_dist=det1_dist/det1_count;
    end
    if(det1_count>1)
        %getting distance of second derivative
        det21=diff(det11);
        det22=diff(det12);
        det2_count=size(det21,1);
        if(det2_count>0)
            for i=1:det2_count
                temp_det2_dist=0;
                for j=1:no_of_dim
                    temp_det2_dist=temp_det2_dist+(det21(i,j)-det22(i,j))^2;
                end
                det2_dist=det2_dist+sqrt(temp_det2_dist);
            end
            det2_dist=det2_dist/det2_count;
        end
    end
end
alpha=1/3;
beta=1/3;
gamma=1/3;
total_dist=alpha*euc_dist+beta*det1_dist+gamma*det2_dist;
end

