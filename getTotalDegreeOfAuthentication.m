function [] = getTotalDegreeOfAuthentication( u,trial,n,no_of_genuine_samples,no_of_samples,varargin)
% obtains the degree of authentication for each segment of all the samples of the
% given user and then takes the mean of DOAs of all segments of as sample as its TDOA.
% It uses triangular membership functions for both antecedents and the consequent.

global result_folder_name

fprintf('getTotalDegreeOfAuthentication \n');

fout=fopen(sprintf('%s\\Result_U%d_T%d_Trial%d.txt',result_folder_name,u,n,trial),'w');
use_dtw=1;

%----------------processing optional arguments----------------------------%
no_of_opt_args=length(varargin);
if (rem(no_of_opt_args,2)==1)
    error('Optional parameters need to be specified in pairs');
else
    for i=1:2:(no_of_opt_args-1)
        switch varargin{i}            
            case 'use_dtw'
                linear_opt=varargin{i+1};
                if(strcmp(linear_opt,'on'))
                    use_dtw=1;
                else if(strcmp(linear_opt,'off'))
                        use_dtw=0;
                    end
                end            
        end
    end
end
%----------------done processing optional arguments-----------------------%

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
if(use_dtw)
    antecedent_shape_tri=importdata('antecedent_shape_tri.txt');
    antecedent_dynamic_tri=importdata('antecedent_dynamic_tri.txt');
    consequent_tri=importdata('consequent_tri.txt');
    rule_base=importdata('rule_base.txt');
else
    antecedent_shape_tri=importdata('antecedent_shape_tri_no_dtw.txt');
    antecedent_dynamic_tri=importdata('antecedent_dynamic_tri_no_dtw.txt');
    consequent_tri=importdata('consequent_tri_no_dtw.txt');
    rule_base=importdata('rule_base_no_dtw.txt');
end

% the last file above contains a 2D array of integers that represent rule
% ids of the consequent function. Each such id corresponds to the
% consequent rule that is evoked if the antecedent rules of the corresponding column(for shape
% tdom) and row(for dynamic tdom) are fired.

genuine_count=0;
forgery_count=0;

tdom_file=sprintf('Temp\\TDOM_U%d_Trial%d.mat',u,trial);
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
        seg_tdoa=getConsequentValue(dynamic_fired_rules,shape_fired_rules,consequent_tri,rule_base);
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
    dlmwrite(sprintf('Temp\\TDOA_U%d_Trial%d_S_%d.txt',u,trial,s),tdoa_mat,'delimiter','\t','precision','%12.6f');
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

