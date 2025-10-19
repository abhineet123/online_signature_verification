function [] = getTotalDegreeOfMatch(u,trial,no_of_samples,shape_feat_count,dynamic_feat_count,varargin)
% obtains the degree of match for each segment of all the samples of the
% given user.
fprintf('getTotalDegreeOfMatch \n');

general_parameters=0;
weighted_flag=1;
db='svc';
%processing optional arguments
no_of_opt_args=length(varargin);
if (rem(no_of_opt_args,2)==1)
    error('Optional parameters need to be specified in pairs');
else
    for i=1:2:(no_of_opt_args-1)
        switch varargin{i}
            case 'use_general_parameters'
                linear_opt=varargin{i+1};
                if(~strcmp(linear_opt,'off'))
                    general_parameters=1;
                    db=linear_opt;
                else if(strcmp(linear_opt,'off'))
                        general_parameters=0;
                    end
                end
            case 'use_weighted_tdom'
                linear_opt=varargin{i+1};
                if(~strcmp(linear_opt,'off'))
                    general_parameters=1;
                    weighted_flag=1;
                else if(strcmp(linear_opt,'off'))
                        weighted_flag=0;
                    end
                end
        end
    end
end

if(general_parameters)
    parameter_file=sprintf('general_parameters_%s.mat',db);
    fprintf('Importing general parameters from %s.\n',parameter_file);
    parameter_struct=load(parameter_file);
    feature_mean=parameter_struct.feature_mean;
    feature_var=parameter_struct.feature_var;
end

dom_file=sprintf('Temp\\DOM_U%d_Trial%d.mat',u,trial);
dom_struct=load(dom_file);
dom_mat_cell=dom_struct.dom_mat_cell;

stat_file=sprintf('Temp\\Stat_Feat_U%d_Trial%d.mat',u,trial);
stat_struct=load(stat_file);
feat_mean=stat_struct.feat_mean;
feat_var=stat_struct.feat_var;
%feat_std=stat_struct.feat_std;
no_of_segments=size(feat_mean,1);
no_of_features=size(feat_mean,2);

if(shape_feat_count+dynamic_feat_count~=no_of_features)
    error('Inconsistency in number of features.');
end

tdom_mat_cell=cell(no_of_samples,1);
for s=1:no_of_samples
    dom_mat=dom_mat_cell{s};
    tdom_mat=zeros(no_of_segments,2);
    for seg=1:no_of_segments
        shape_dom=dom_mat(seg,1:shape_feat_count)';
        dynamic_dom=dom_mat(seg,shape_feat_count+1:no_of_features)';
        if(~weighted_flag)
            seg_shape_tdom=mean(shape_dom);
            seg_dynamic_tdom=mean(dynamic_dom);
        else
            nrim=zeros(no_of_features,1);
            for feat=1:no_of_features
                if(general_parameters)
                    general_mean=feature_mean(feat);
                    general_var=feature_var(feat);
                    user_mean=feat_mean(seg,feat);
                    user_var=feat_var(seg,feat);
                    rim=(general_mean-user_mean)/sqrt(general_var+user_var);
                else
                    xv=feat_var(seg,feat);
                    xm=feat_mean(seg,feat);
                    norm_factor=xv+1;
                    rim=xm/norm_factor;
                end
                nrim(feat,1)=1/(1+exp(-rim));
            end
            shape_nrim=nrim(1:shape_feat_count,:);
            dynamic_nrim=nrim(shape_feat_count+1:no_of_features,:);
            
            shape_weigths=shape_nrim./sum(shape_nrim);
            dynamic_weigths=dynamic_nrim./sum(dynamic_nrim);
            
            seg_shape_tdom=sum(shape_dom.*shape_weigths);
            seg_dynamic_tdom=sum(dynamic_dom.*dynamic_weigths);
        end
        seg_tdom=horzcat(seg_shape_tdom,seg_dynamic_tdom);
        tdom_mat(seg,:)=seg_tdom;
    end
    dlmwrite(sprintf('Temp\\TDOM_U%d_Trial%d_S_%d.txt',u,trial,s),tdom_mat,'delimiter','\t','precision','%12.6f');
    tdom_mat_cell{s}=tdom_mat;
end

tdom_file=sprintf('Temp\\TDOM_U%d_Trial%d.mat',u,trial);
save(tdom_file,'tdom_mat_cell');
end

