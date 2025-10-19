function [overall_mean_diff] = getAccumulatedMeanDifference( minu,maxu,n,no_of_samples,no_of_trials,folder_name )
%UNTITLED2 Summary of this function goes here
%   Detailed explanation goes here
no_of_genuine_samples=20;
diff_count=0;
no_of_users=maxu-minu+1;
total_count=no_of_users*no_of_trials;
acc_mean_diff=zeros(total_count,1);
for u=minu:maxu
    user_diff=zeros(no_of_trials,1);
    for trial=1:no_of_trials
        file_name=sprintf('%s\\Result_U%d_T%d_Trial%d.txt',folder_name,u,n,trial);
        data=importdata(file_name);
        genuine_match=data(n+1:no_of_genuine_samples,:);
        forgery_match=data(no_of_genuine_samples+1:no_of_samples,:);
        %mean_diff=getMeanDifference(genuine_match,forgery_match);
        mean_diff=getMeanDifference2(genuine_match,forgery_match);
        diff_count=diff_count+1;
        acc_mean_diff(diff_count)=mean_diff;
        user_diff(trial)=mean_diff;
    end
    user_mean_diff=mean(user_diff);
    fprintf('Mean difference for user %d=%f\n',u,user_mean_diff);
end
overall_mean_diff=mean(acc_mean_diff);
fprintf('Overall mean difference=%f\n',overall_mean_diff);
end

