shader_type canvas_item;
#include "res://themes/shaders/screen_post_processing_effects/HSV_OrderedDithering.gdshaderinc"


uniform vec2 filter_scale = vec2(1, 1);
uniform vec2 filter_offset = vec2(0, 0);
uniform uint filter_level = 5;


uniform uvec4 color_space_division = uvec4(0, 0, 1, 3);
uniform sampler2D screen_texture: hint_screen_texture;


void fragment()
{
    COLOR = get_hsv_dithered_color(
        screen_texture, SCREEN_PIXEL_SIZE, SCREEN_UV,
        filter_scale, filter_offset, filter_level, color_space_division
    );
}
