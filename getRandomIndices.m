function [random_indices] = getRandomIndices( no_of_training_samples,no_of_genuine_samples,no_of_trials)
%UNTITLED Summary of this function goes here
%   Detailed explanation goes here
fprintf('Getting random sample indices.\n');
random_indices=zeros(no_of_trials,no_of_genuine_samples);
indices_count=0;
for i=1:no_of_trials
    temp_index=randperm(no_of_genuine_samples);
    
    while(isExistingIndex(temp_index(1:no_of_training_samples),random_indices(1:indices_count,1:no_of_training_samples)))
        temp_index=randperm(no_of_genuine_samples);
    end
    
    indices_count=indices_count+1;
    random_indices(indices_count,:)=temp_index;
end
dlmwrite('random_indices.txt',random_indices,'delimiter',' ','precision','%-5d');
dlmwrite('Temp\\random_indices.dat',random_indices,'delimiter',' ','precision','%-5d');
end

