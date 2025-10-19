function [] = createSamplePartitions(nop,u,n)
feature_flag=1;
for s=1:40
    p=1;
    fname=sprintf('Norm_Data\\NU%dS%d.TXT',u,s);
    data=importdata(fname);
    partition_indexes=partitionByVerticalExtrema( data(:,1) );
    s=input('Press any key to continue.\n','s');
    dsize=size(data);
    k=rem(dsize(1),nop);
    m=floor(dsize(1)/nop);
    m2=m+min(1,k);
    k=k-1;
    if(nop>dsize(1))
        disp('\nToo many partitions!\n');
        exit;
    end
    for i=1:dsize(1)
        r=rem(i-1,m2)+1;
        temp(r,:)=data(i,:);
        if(r==m2)
            if(feature_flag)
                shape_feat=extractShapeFeatures(temp);
                dyn_feat=extractDynamicFeatures(temp);
                tfeat(p,:)=horzcat(shape_feat,dyn_feat);
            else
                if(r>1)
                    tfeat(p,:)=mean(temp);
                else
                    tfeat(p,:)=temp;
                end
            end
            if(s<=n)
                dlmwrite(sprintf('Temp\\U%dP%dM.txt',u,p),tfeat(p,:),'-append','delimiter','\t','precision','%012.6f');
            end
            
            clear temp;
            p=p+1;
            if(k>0)
                k=k-1;
            else
                m2=m;
            end
        end
    end
    dlmwrite(sprintf('Temp\\PU%dS%dM.txt',u,s),tfeat,'delimiter',' ','precision','%012.6f');
    clear tmean;
    clear data;
end
%for p=1:nop
%dlmwrite(sprintf('U%dP%dM.txt',u,p),tmean(1:n,:,p),'delimiter',' ','precision','%012.6f');
%end
end