function [] = deleteFiles(minu,maxu,no_of_trials,folder)
for u=minu:maxu
    for trial=1:no_of_trials
        deleteMiscFiles(u,trial,folder);
    end
end
end

