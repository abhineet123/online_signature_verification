function [no_of_strokes,total_stroke_time] = getPenDownTime(time_vector,pen_down_vector)
total_stroke_time=0;
no_of_strokes=0;
no_of_points=length(time_vector);
found_stroke=0;
start_index=1;
end_index=1;
for i=1:no_of_points
    if(pen_down_vector(i)==0)
        if(end_index>start_index)
            stroke_time=time_vector(end_index)-time_vector(start_index);
            total_stroke_time=total_stroke_time+stroke_time;
            no_of_strokes=no_of_strokes+1;
        end
        found_stroke=0;
    else
        if(~found_stroke)
            start_index=i;
            found_stroke=1;
        end
        end_index=i;
    end
end

if((found_stroke)&&(end_index>start_index))
    stroke_time=time_vector(end_index)-time_vector(start_index);
    total_stroke_time=total_stroke_time+stroke_time;
    no_of_strokes=no_of_strokes+1;
end

end

