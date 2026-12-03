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



// CRT + Fragment Section.
uniform sampler2D scanline_transition_gradient;
uniform float scanline_move_speed = 0.2f;
uniform float scanline_width = 2.f;
uniform float blackline_width = 1.f;
uniform float transition_width = 1.f;
uniform float curve_angle_span: hint_range(0.f, 90.f, 0.001f) = 30.f;
uniform sampler2D cutoff_transition_gradient;
uniform vec2 uv_cutoff_start = vec2(0.8f);
uniform vec2 uv_cutoff_end = vec2(1.f);


void fragment()
{
    vec4 color;

    vec2 curved_uv;
    if (curve_angle_span <= 0.00001f)
    {
        curved_uv = UV;
    }
    else
    {
        curved_uv = (UV - 0.5f) * 2.f;
        if (any(greaterThan(abs(curved_uv), vec2(0.00001f))))
        {
            float curve_angle_rad_span = radians(curve_angle_span);
            curved_uv = (
                normalize(curved_uv) *
                asin(
                    length(curved_uv) *
                    sin(curve_angle_rad_span)
                ) / curve_angle_rad_span
            ) * 0.5f + 0.5f;
        }
        else curved_uv = UV;
    }
    
    float start_to_blackline = scanline_width + transition_width;
    float start_to_end_transition = start_to_blackline + blackline_width;
    float pattern_width = start_to_end_transition + transition_width;
    
    float scanline_position = mod(
        // Make the scanline move a bit.
        curved_uv.y / TEXTURE_PIXEL_SIZE.y + (TIME * scanline_move_speed),
        pattern_width
    );
    if (scanline_position < 0.f) scanline_position += pattern_width;
    
    if (scanline_position < scanline_width)
    {
        // Get the pixel colour from
        // the dithered and color ramped texture.
        color = get_ramped_dithered_color(
            TEXTURE, TEXTURE_PIXEL_SIZE, curved_uv
        );
    }
    else if (scanline_position < start_to_blackline)
    {
        vec4 transition_color = texture(
            scanline_transition_gradient, vec2(
                1.f -
                (scanline_position - scanline_width) /
                transition_width, 0.f
            )
        );
        // Get the pixel colour from
        // the dithered and color ramped texture.
        vec4 screen_color = get_ramped_dithered_color(
            TEXTURE, TEXTURE_PIXEL_SIZE, curved_uv
        );
        color = vec4(mix(
            screen_color.rgb, transition_color.rgb,
            transition_color.a
        ), screen_color.a);
    }
    else if (scanline_position < start_to_end_transition)
    {
        color.rgb = texture(scanline_transition_gradient, vec2(0.f)).rgb;
        color.a = get_ramped_dithered_color(
            TEXTURE, TEXTURE_PIXEL_SIZE, curved_uv
        ).a;
    }
    else
    {
        vec4 transition_color = texture(
            scanline_transition_gradient, vec2(
                (scanline_position - start_to_end_transition) /
                transition_width, 0.f
            )
        );
        // Get the pixel colour from
        // the dithered and color ramped texture.
        vec4 screen_color = get_ramped_dithered_color(
            TEXTURE, TEXTURE_PIXEL_SIZE, curved_uv
        );
        color = vec4(mix(
            screen_color.rgb, transition_color.rgb,
            transition_color.a
        ), screen_color.a);
    }
    
    vec2 norm_disp_uv = abs((curved_uv - 0.5f) * 2.f);
    float transition_position = 1.f;
    
    if (norm_disp_uv.x >= uv_cutoff_start.x)
    {
        if (uv_cutoff_start.x >= uv_cutoff_end.x)
        {
            transition_position = 0.f;
        }
        else
        {
            transition_position = (
                1.f - (norm_disp_uv.x - uv_cutoff_start.x) /
                (uv_cutoff_end.x - uv_cutoff_start.x)
            );
        }
    }
    if (norm_disp_uv.y >= uv_cutoff_start.y)
    {
        if (uv_cutoff_start.y >= uv_cutoff_end.y)
        {
            transition_position = 0.f;
        }
        else
        {
            transition_position = min(
                transition_position,
                1.f - (norm_disp_uv.y - uv_cutoff_start.y) /
                (uv_cutoff_end.y - uv_cutoff_start.y)
            );
        }
    }
    
    if (transition_position < 1.f)
    {
        vec4 transition_color = texture(
            cutoff_transition_gradient,
            vec2(transition_position, 0.f)
        );
        color.rgb = mix(
            color.rgb, transition_color.rgb, transition_color.a
        );
    }
    
    COLOR = color * modulate_color;
}
