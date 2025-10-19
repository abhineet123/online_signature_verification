function [] = createMamdaniFigure()
%UNTITLED Summary of this function goes here
%   Detailed explanation goes here
line_width=2.5;
font_size=16;
plot_x=[0 10 20 30 40 50 60 70 80 90 100];

%--------------------------Rule 1--------------------------%
plot_y=[0 0 0 0 0 0 0 0 0 0 1];
subplot(4,3,1);
plot(plot_x,plot_y,'LineWidth',line_width,'Color','black');
xlabel('TDOM of Dynamics(%)','FontSize',font_size);
ylabel('Rule 1','FontSize',font_size);

plot_y=[0 0 0 0 0 0 0 0 0 1 0];
subplot(4,3,2);
plot(plot_x,plot_y,'LineWidth',line_width,'Color','black');
xlabel('TDOM of Shape(%)','FontSize',font_size);

plot_y=[0 0 0 0 0 0 0 0 0 1 0];
subplot(4,3,3);
plot(plot_x,plot_y,'LineWidth',line_width,'Color','black');
xlabel('DOA of Segment(%)','FontSize',font_size);
hold on;
plot_y=[0 0 0 0 0 0 0 0 0 0.2 0];
plot(plot_x,plot_y,'LineWidth',line_width,'Color','black');
hold off;

%--------------------------Rule 2--------------------------%
plot_y=[0 0 0 0 0 0 0 0 0 0 1];
subplot(4,3,4);
plot(plot_x,plot_y,'LineWidth',line_width,'Color','black');
xlabel('TDOM of Dynamics(%)','FontSize',font_size);
ylabel('Rule 2','FontSize',font_size);

plot_y=[0 0 0 0 0 0 0 0 1 0 0];
subplot(4,3,5);
plot(plot_x,plot_y,'LineWidth',line_width,'Color','black');
xlabel('TDOM of Shape(%)','FontSize',font_size);

plot_y=[0 0 0 0 0 0 0 0 1 0 0];
subplot(4,3,6);
plot(plot_x,plot_y,'LineWidth',line_width,'Color','black');
xlabel('DOA of Segment(%)','FontSize',font_size);
hold on;
plot_y=[0 0 0 0 0 0 0 0 0.2 0 0];
plot(plot_x,plot_y,'LineWidth',line_width,'Color','black');
hold off;

%--------------------------Rule 3--------------------------%
plot_y=[0 0 0 0 0 0 0 0 0 1 0];
subplot(4,3,7);
plot(plot_x,plot_y,'LineWidth',line_width,'Color','black');
xlabel('TDOM of Dynamics(%)','FontSize',font_size);
ylabel('Rule 3','FontSize',font_size);

plot_y=[0 0 0 0 0 0 0 0 0 1 0];
subplot(4,3,8);
plot(plot_x,plot_y,'LineWidth',line_width,'Color','black');
xlabel('TDOM of Shape(%)','FontSize',font_size);

plot_y=[0 0 0 0 0 0 0 0 1 0 0];
subplot(4,3,9);
plot(plot_x,plot_y,'LineWidth',line_width,'Color','black');
xlabel('DOA of Segment(%)','FontSize',font_size);
hold on;
plot_y=[0 0 0 0 0 0 0 0 0.7 0 0];
plot(plot_x,plot_y,'LineWidth',line_width,'Color','black');
hold off;

%--------------------------Rule 4--------------------------%
plot_y=[0 0 0 0 0 0 0 0 0 1 0];
subplot(4,3,10);
plot(plot_x,plot_y,'LineWidth',line_width,'Color','black');
xlabel('TDOM of Dynamics(%)','FontSize',font_size);
ylabel('Rule 4','FontSize',font_size);

plot_y=[0 0 0 0 0 0 0 0 1 0 0];
subplot(4,3,11);
plot(plot_x,plot_y,'LineWidth',line_width,'Color','black');
xlabel('TDOM of Shape(%)','FontSize',font_size);

plot_y=[0 0 0 0 0 0 0 1 0 0 0];
subplot(4,3,12);
plot(plot_x,plot_y,'LineWidth',line_width,'Color','black');
xlabel('DOA of Segment(%)','FontSize',font_size);
hold on;
plot_y=[0 0 0 0 0 0 0 0.3 0 0 0];
plot(plot_x,plot_y,'LineWidth',line_width,'Color','black');
hold off;
    
    

end

