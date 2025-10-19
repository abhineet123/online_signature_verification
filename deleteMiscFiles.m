function [] = deleteMiscFiles(u,trial,folder_name)

dist_file=sprintf('%s\\DTW_dist_U%d_Trial%d.mat',folder_name,u,trial);
stat_file=sprintf('%s\\Stat_Feat_U%d_Trial%d.mat',folder_name,u,trial);
mean_feature_file=sprintf('%s\\Feat_U%d_Trial%d.mat',folder_name,u,trial);
sample_feature_file=sprintf('%s\\P_U%d_Trial%d.mat',folder_name,u,trial);
dom_file=sprintf('%s\\DOM_U%d_Trial%d.mat',folder_name,u,trial);
tdom_file=sprintf('%s\\TDOM_U%d_Trial%d.mat',folder_name,u,trial);

delete(dist_file,stat_file,mean_feature_file,sample_feature_file,dom_file,tdom_file);
delete('Temp/*.txt');

end

