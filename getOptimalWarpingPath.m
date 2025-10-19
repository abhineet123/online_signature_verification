function [ optimal_path,optimal_cost ] = getOptimalWarpingPath(data1,index1,data2,index2,cost_method)
% obtains the optimal matching path between the two sets of data using
% dynamic time warping with the specified method used to calculate the cost
% between two samples.

global dtw_flag

switch cost_method
    case 'euclidean'
        cost_function=@getEuclideanDistance;
    case 'manhattan'
        cost_function=@getManhattanDistance;
    case 'dtw'
        cost_function=@getDTWDistance;
    otherwise
        fprintf('Invalid cost function specified. Using Euclidean distance by default.\n');
        cost_function=@getEuclideanDistance;
end
n1=size(index1,1);
n2=size(index2,1);
cost_mat=zeros(n1,n2);
for i=1:n1
    str1=data1(index1(i,1):index1(i,2),:);
    no_of_points1=size(str1,1);
    for j=1:n2
        str2=data2(index2(j,1):index2(j,2),:);
        no_of_point2=size(str2,1);
        if(no_of_points1==1&&no_of_point2==1)
            final_str1=str1(:,1:2);
            final_str2=str2(:,1:2);
            final_cost_function=cost_function;
        else if(dtw_flag)
                final_str1=str1(:,1:2);
                final_str2=str2(:,1:2);
                final_cost_function=@getDTWDistance;
            else if(no_of_points1<no_of_point2)
                    final_str2=str2(:,1:2);
                    final_str1=equalizeNumberOfPoints(final_str2,str1(:,1:2));
                    final_cost_function=cost_function;
                else
                    final_str1=str1(:,1:2);
                    final_str2=equalizeNumberOfPoints(final_str1,str2(:,1:2));
                    %final_cost_function=cost_function;
                    final_cost_function=cost_function;
                    %s=input('Press any key to continue.\n','s');
                end
            end
        end
        cost_mat(i,j)=final_cost_function(final_str1,final_str2);
        if(cost_mat(i,j)<0)
            return;
        end
    end
end

acc_cost_mat=zeros(n1,n2);
for i=1:n1
    sum=0;
    for j=1:i
        sum=sum+cost_mat(j,1);
    end
    acc_cost_mat(i,1)=sum;
end

for i=1:n2
    sum=0;
    for j=1:i
        sum=sum+cost_mat(1,j);
    end
    acc_cost_mat(1,i)=sum;
end

for i=2:n1
    for j=2:n2
        [min_row,min_col]=getMinimumIndex(acc_cost_mat,i,j);
        min_cost=acc_cost_mat(min_row,min_col);
        acc_cost_mat(i,j)=min_cost+cost_mat(i,j);
    end
end
path_count=1;
warp_path(1,1)=n1;
warp_path(1,2)=n2;
path_end_flag=1;
while(path_end_flag)
    p1=warp_path(path_count,1);
    p2=warp_path(path_count,2);
    if((p1==1)&&(p2==1))
        break;
    else if(p1==1)
            new_p1=1;
            new_p2=p2-1;
        else if(p2==1)
                new_p2=1;
                new_p1=p1-1;
            else
                [new_p1,new_p2]=getMinimumIndex(acc_cost_mat,p1,p2);
            end
        end
    end
    path_count=path_count+1;
    warp_path(path_count,1)=new_p1;
    warp_path(path_count,2)=new_p2;
end
optimal_path=zeros(path_count,2);
for i=1:path_count
    optimal_path(i,:)=warp_path(path_count-i+1,:);
end
optimal_cost=acc_cost_mat(n1,n2)/path_count;
end




