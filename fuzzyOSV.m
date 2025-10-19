function [] =fuzzyOSV(nop,n,minu,maxu,pre_process_flag)
%fuzzyOSV +Syntax:fuzzyOSV(nop,n,minu,maxu) where
%nop=number of partitions  n=number of training samples minu,maxu:users to
%test
if(pre_process_flag)
    preProcessData(minu,maxu);
end

for u=minu:maxu
    c=clock;
    fprintf('Processing User %d.\n\tStarted: %02d:%02d:%06.3f',u,c(4),c(5),c(6));
    
    tstart=tic;
    
    createSamplePartitions(nop,u,n);
    getPMV(u,nop);
    
    getSampleMeanMF(u,n);
    testSignatureMean(u,nop,n);
    
    tend=toc(tstart);
    c=clock;
    fprintf('\tDone: %02d:%02d:%06.3f\tTime Taken: %09.6f seconds\n',c(4),c(5),c(6),tend);
    deleteFiles(u);
end
getSuccessRate(nop,n,minu,maxu);
clear;
end

