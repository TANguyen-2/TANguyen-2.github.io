shader_type canvas_item;
#include "res://themes/shaders/post_processing_effects/HSV_OrderedDithering.gdshaderinc"
#include "res://themes/shaders/conversions/RGB_HSL_Conversion.gdshaderinc"


varying vec4 modulate_color;

void vertex()
{
    modulate_color = COLOR;
}



// Dithering Helper.

uniform vec2 filter_scale = vec2(1, 1);
uniform vec2 filter_offset = vec2(0, 0);
uniform uint filter_level = 5;

uniform uvec4 color_space_division = uvec4(0, 0, 1, 3);

vec4 get_dithered_color(
    sampler2D sample_texture, vec2 texture_pixel_size, vec2 texture_uv
)
{
    return get_hsv_dithered_color(
        sample_texture, texture_pixel_size, texture_uv,
        filter_scale, filter_offset, filter_level, color_space_division
    );
}

// ----------------------------------------------------------------------------



// Color Ramp Helper.

uniform sampler2D color_ramp;

vec4 ramp_color_hsL(vec4 color)
{
	color.rgb = texture(color_ramp, vec2(RGBtoHSL(color.rgb).z, 0.f)).rgb;
    return color;
}

// ----------------------------------------------------------------------------



vec4 get_ramped_dithered_color(
    sampler2D sample_texture, vec2 texture_pixel_size, vec2 texture_uv
)
{
    return ramp_color_hsL(
        get_dithered_color(sample_texture, texture_pixel_size, texture_uv)
    );
}



void fragment()
{
    COLOR = get_ramped_dithered_color(
        TEXTURE, TEXTURE_PIXEL_SIZE, UV
    ) * modulate_color;
}
