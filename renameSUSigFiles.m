function [] = renameSUSigFiles( minu,maxu )
% used to rename the raw SUSig files to remove discontinuity in the
% numbering of files with respect to the user id.

valid_id=0;
no_of_samples=10;
for u=minu:maxu
    next_user=0;
    user_count=0;
    for session=1:3
        for sample=1:no_of_samples
            if(session==3)
                file_name=sprintf('SUSig_Data\\%03d_f_%d.sig',u,sample);
            else
                file_name=sprintf('SUSig_Data\\%03d_%d_%d.sig',u,session,sample);
            end
            if(exist(file_name,'file'))
                if(user_count==0)
                    valid_id=valid_id+1;
                end
                
                data=dlmread(file_name,' ',2,0);
                if(valid_id<u)
                    delete(file_name);
                    if(session==3)
                        file_name=sprintf('SUSig_Data\\%03d_f_%d.sig',valid_id,sample);
                    else
                        file_name=sprintf('SUSig_Data\\%03d_%d_%d.sig',valid_id,session,sample);
                    end
                end
                dlmwrite(file_name,data,'delimiter','\t','precision','%012.6f');
            else
                if(user_count>1)
                    fprintf('User %-3d Session %-3d Sample %-3d missing\n',u,session,sample);
                else
                    fprintf('Files for user %d missing.\n',u);
                    next_user=1;
                    break;
                end
            end
            user_count=user_count+1;
        end
        if(next_user)
            break;
        end
    end
    fprintf('u=%d valid_id=%d\n',u,valid_id);
end
end
