shader_type canvas_item;
#include "res://themes/shaders/post_processing_effects/HSV_OrderedDithering.gdshaderinc"


uniform vec2 filter_scale = vec2(1, 1);
uniform vec2 filter_offset = vec2(0, 0);
uniform uint filter_level = 5;


uniform uvec4 color_space_division = uvec4(0, 0, 1, 3);


varying vec4 modulate_color;

void vertex()
{
    modulate_color = COLOR;
}


void fragment()
{
    COLOR = get_hsv_dithered_color(
        TEXTURE, TEXTURE_PIXEL_SIZE, UV,
        filter_scale, filter_offset, filter_level, color_space_division
    ) * modulate_color;
}
