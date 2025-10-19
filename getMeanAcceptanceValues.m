function [] = getMeanAcceptanceValues( u,no_of_trials,genuine_sample_count,forged_sample_count )
% Finds the mean acceptance values of all samples over all the trials and
% writes these to an ASCII file as well as a binary file.

global result_folder_name

gres_mat=zeros(no_of_trials,genuine_sample_count);
fres_mat=zeros(no_of_trials,forged_sample_count);
for trial=1:no_of_trials
    match_file=sprintf('%s\\Match_U%d_Trial%d.mat',result_folder_name,u,trial);
    if(~exist(match_file,'file'))
        fprintf('File containing the results of matching not found.\n');
        return;
    end
    match_struct=load(match_file);
    delete(match_file);
    gres=match_struct.genuine_match;
    fres=match_struct.forgery_match;
    gres_mat(trial,:)=gres;
    fres_mat(trial,:)=fres;
end
if(no_of_trials>1)
    genuine_match=mean(gres_mat);
    forgery_match=mean(fres_mat);
else
    genuine_match=gres_mat;
    forgery_match=fres_mat;
end
match_file=sprintf('%s\\Match_U%d.mat',result_folder_name,u);
save(match_file,'genuine_match','forgery_match');

fout=fopen(sprintf('%s\\Result_U%d_Mean.txt',result_folder_name,u),'w');

for s=1:genuine_sample_count
    fprintf(fout,'%f\n', genuine_match(s));
end
fprintf(fout,'\n');
for s=1:forged_sample_count
    fprintf(fout,'%f\n', forgery_match(s));
end
mean_diff=getMeanDifference(genuine_match,forgery_match);
fprintf(fout,'\n\nMean Difference=%f\n',mean_diff);
fclose(fout);

end

