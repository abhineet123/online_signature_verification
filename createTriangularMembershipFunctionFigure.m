function [] = createTriangularMembershipFunctionFigure()
%UNTITLED Summary of this function goes here
%   Detailed explanation goes here
line_width=2.5;
font_size=20;
plot_x=[0 10 20 30 40 50 60 70 80 90 100];
init_plot_y=[0 0 0 0 0 0 0 0 0 0 0];

axes('LineWidth',line_width,'FontSize',font_size);

hold on;
current_y=1.05;
for i=1:11
    current_x=plot_x(i);
    txt_label=sprintf('%d',12-i);
    text(current_x,current_y,txt_label,'FontSize',font_size+2);
    plot_y=init_plot_y;
    plot_y(i)=1;
    plot(plot_x,plot_y,'LineWidth',line_width,'Color','black');
end
text(-15,1.05,'Linguistic ID ->','FontSize',font_size+2);
plot_y=[1 1 1 1 1 1 1 1 1 1 1];
plot(plot_x,plot_y,'LineWidth',line_width,'Color','black');
plot([100 100],[1 0],'LineWidth',line_width,'Color','black');
hold off;

xlabel('TDOM of Shape/Dynamics or DOA of segment(%)','FontSize',font_size);
ylabel('Membership Value','FontSize',font_size);

end

