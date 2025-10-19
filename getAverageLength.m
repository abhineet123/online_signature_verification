function [mean_length] = getAverageLength(minu,maxu,no_of_samples,data_folder)
%UNTITLED3 Summary of this function goes here
%   Detailed explanation goes here
data_count=0;
for u=minu:maxu
    for s=1:no_of_samples
        fname=sprintf('%s\\NU%dS%d.TXT',data_folder,u,s);
        data=importdata(fname);
        data_count=data_count+1;
        data_length(data_count)=length(data);
    end
    fprintf('Done user %d\n',u);
end
mean_length=mean(data_length);
max_length=max(data_length);
min_length=min(data_length);
fprintf('Mean length=%f\nMax length=%f\nMin length=%f\n',mean_length,max_length,min_length);

end

