function [] = testSignatureSamples( u,n,no_of_genuine_samples,no_of_samples,trial)
% tests the membership values of each of the samples to obtain the percent
% of values that lie above the threshold defined by the minimum membership
% value over all the training samples for the corresponding feature of the
% corresponding segment.
global result_folder_name

fprintf('\n testSignatureSamples \n');
fout=fopen(sprintf('%s\\Result_U%d_T%d_Trial%d.txt',result_folder_name,u,n,trial),'w');
mf_file=sprintf('Temp\\MF_U%d.mat',u);
mf_sruct=load(mf_file);
mf_mat_cell=mf_sruct.mf_mat_cell;

tdata_file=sprintf('Temp\\MF_U%dT.mat',u);
tdata_struct=load(tdata_file);
tdata_mat=tdata_struct.tdata_mat;

genuine_match=zeros(no_of_genuine_samples-n,1);
forgery_match=zeros(no_of_samples-no_of_genuine_samples,1);
genuine_count=0;
forgery_count=0;

for s=1:no_of_samples
    count=0;
    mdata=mf_mat_cell{s};
    dsize=size(mdata);
    no_of_segments=dsize(1);
    no_of_features=dsize(2);
    for p=1:no_of_segments
        tdata=tdata_mat{p};
        tmin=min(tdata);
        tmax=max(tdata);
        for k=1:no_of_features
            %if((mdata(p,k)>=tmin(k))&&(mdata(p,k)<=tmax(k)))
            % count=count+1;
            % end
            if(mdata(p,k)>=tmin(k)&&(mdata(p,k)<=tmax(k)||1))
                count=count+1;
            else if(s<=n)
                    fprintf('u=%d s=%d p=%d k=%d.\n mdata=%f tmin=%d\n',u,s,p,k,mdata(p,k),tmin(k));
                    mdata=mdata
                    tdata=tdata
                    tmin=tmin
                    %s=input('Press any key to continue.\n','s');
                end
            end
            
        end
        clear tdata;
    end
    pm=(double(count)/double(no_of_segments*no_of_features))*100;
    fprintf(fout,'%f\n',pm);
    if(s>n)
        if(s<=no_of_genuine_samples)
            genuine_count=genuine_count+1;
            genuine_match(genuine_count)=pm;
        else
            forgery_count=forgery_count+1;
            forgery_match(forgery_count)=pm;
        end
    end
    if((s==n)||(s==no_of_genuine_samples))
        fprintf(fout,'\n');
    end
    clear mdata;
end
mean_diff=getMeanDifference(genuine_match,forgery_match);
fprintf(fout,'\n\nMean Difference=%f\n',mean_diff);
fclose(fout);
match_file=sprintf('%s\\Match_U%d_Trial%d.mat',result_folder_name,u,trial);
save(match_file,'genuine_match','forgery_match');
end
