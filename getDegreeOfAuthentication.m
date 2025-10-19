function [] = getDegreeOfAuthentication( u,n,no_of_genuine_samples,no_of_samples,trial)
% obtains the total degree of authentication for each segment of all the samples of the
% given user. It uses triangular membership function.

global result_folder_name

fout=fopen(sprintf('%s\\Result_U%d_T%d_Trial%d.txt',result_folder_name,u,n,trial),'w');

% the following three files contain the parameter values of the triangular membership functions
% associated with each of the fuzzy linguistic variables associated with
% the shape and dynamic tdom and consequent function respectively. Each row in a file specifies the parameters of one
% variable in order from greatest to smallest. Number of linguistic variables
% is thus equal to the number of rows in these files.
% e.g. if a function gives non zero values from 80 to 100 with value of 1
% at 90 then the parameters will be specified as:
% 100 90 80
% if a function gives 1 for all values either smaller or greater than the
% middle parameter then the first or last of these parameters
% is specified as 'inf' or '-inf' respectively.
antecedent_shape_tri=importdata('antecedent_shape_tri.txt');
antecedent_dynamic_tri=importdata('antecedent_dynamic_tri.txt');
consequent_tri=importdata('consequent_tri.txt');

% the following file contains a 2D array of integers that represent rule
% ids of the consequent function. Each such id corresponds to the
% consequent rule that is evoked if the antecedent rules of the corresponding row(for shape
% tdom) and column(for dynamic tdom) are fired.
rule_base=importdata('rule_base.txt');

genuine_count=0;
forgery_count=0;

tdom_file=sprintf('Temp\\TDOM_U%d.mat',u);
tdom_struct=load(tdom_file);
tdom_mat_cell=tdom_struct.tdom_mat_cell;
mean_tdoa=zeros(no_of_samples,1);
tdoa_mat_cell=cell(no_of_samples,1);

for s=1:no_of_samples
    tdom_mat=tdom_mat_cell{s};
    no_of_segments=size(tdom_mat,1);
    tdoa_mat=zeros(no_of_segments,1);
    for i=1:no_of_segments
        seg_tdom=tdom_mat(i,:);
        shape_fired_rules=getFiredRules(seg_tdom(1),antecedent_shape_tri);
        dynamic_fired_rules=getFiredRules(seg_tdom(2),antecedent_dynamic_tri);
        seg_tdoa=getConsequentValue(shape_fired_rules,dynamic_fired_rules,consequent_tri,rule_base);
        tdoa_mat(i,1)=seg_tdoa;
    end
    if(no_of_segments>1)
        mean_tdoa(s,1)=mean(tdoa_mat);
    else
        mean_tdoa(s,1)=tdoa_mat;
    end
    fprintf(fout,'%f\n', mean_tdoa(s,1));
    if(s>n)
        if(s<=no_of_genuine_samples)
            genuine_count=genuine_count+1;
            genuine_match(genuine_count)= mean_tdoa(s,1);
        else
            forgery_count=forgery_count+1;
            forgery_match(forgery_count)= mean_tdoa(s,1);
        end
    end
    if((s==n)||(s==no_of_genuine_samples))
        fprintf(fout,'\n');
    end
    dlmwrite(sprintf('Temp\\TDOA_U%d_S_%d.txt',u,s),tdoa_mat,'delimiter','\t','precision','%12.6f');
    tdoa_mat_cell{s}=tdoa_mat;
end
mean_diff=getMeanDifference(genuine_match,forgery_match);
fprintf(fout,'\n\nMean Difference=%f\n',mean_diff);
%file_name=sprintf('Mamdani_U%d.txt',u);
%dlmwrite(file_name,mean_tdoa,'delimiter',' ','precision','%12.6f');
match_file=sprintf('%s\\Match_U%d_Trial%d.mat',result_folder_name,u,trial);
save(match_file,'genuine_match','forgery_match');
fclose(fout);
end

