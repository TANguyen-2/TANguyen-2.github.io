#include "res://themes/shaders/conversions/RGB_HSV_Conversion.gdshaderinc"


float bayer_index_matrix_value(vec2 pos, uint level)
{
    float value = 0.f;
    // Calculate the value for each level.
    for (uint i = 0u; i < level; ++i)
    {
        // Convert position to pixel.
        pos = floor(pos);
        
        // For each level, get the quadrant
        // of the corresponding bayer matrix
        // that the given position is in.
        bvec2 quadrant = bvec2(mod(pos, vec2(2.f)));
        // Get the unscaled value.
        if (quadrant.x)
        {
            if (quadrant.y)
            {
                value = 4.f * value + 1.f;
            }
            else
            {
                value = 4.f * value + 2.f;
            }
        }
        else
        {
            if (quadrant.y)
            {
                value = 4.f * value + 3.f;
            }
            else
            {
                value = 4.f * value;
            }
        }
        
        // Divide the position by 2.
        // This is the conceptually the same as
        // doubling the size of each quadrant.
        pos /= vec2(2.f);
    }
    return value;
}


// color_space_division is the number of
// uniform cuts made to partition each channel.
// For instance, a channel with 2 distinct values would have 1 cut.
// This value is equal to the number of distinct values - 1.
// If this value is 0, the value of the corresponding channel is set to 0.
vec4 get_hsv_dithered_color(
    sampler2D sample_texture, vec2 texture_pixel_size,
    vec2 uv,
    vec2 filter_scale, vec2 filter_offset,
    uint filter_level, uvec4 color_space_division
)
{
    // Get the position of the fragment on
    // the dithering grid overlaid onto the sample_texture.
    vec2 pos = floor(
        (uv / (texture_pixel_size * filter_scale)) - filter_offset
    );
    float filter_size = pow(2.f, float(filter_level));
    pos = mod(pos, filter_size);
    if (pos.x < 0.f)
    {
        pos.x += filter_size;
    }
    if (pos.y < 0.f)
    {
        pos.y += filter_size;
    }
    
    float filter_value = (
        bayer_index_matrix_value(pos, filter_level)
    );
    // Scale it by 1 / (2 * filter sisze)^2
    filter_value /= filter_size * filter_size;
    filter_value -= 0.5f;
    
    vec4 color = texture(sample_texture, uv);
    
    // Convert the color to hsv format to perform dithering.
    color.rgb = RGBtoHSV(color.rgb);
    color.x /= 360.f;
    for (int i = 0; i < 4; ++i)
    {
        if (color_space_division[i] == 0u)
        {
            color[i] = 0.f;
            continue;
        }
        float value_count = float(color_space_division[i]);
        // For the hue channel, we add 1 extra cut (resulting in 1 extra value),
        // since the final and first values are the same.
        if (i == 0) value_count += 1.f;
        
        float increment = 1.f / value_count;
        
        // Snap the colour to the nearest increment
        // after applying the bias from the Bayer's matrix.
        color[i] = round(
            (color[i] + filter_value * increment) * value_count
        ) * increment;
    }
    // Convert the color back to rgb format.
    color.x *= 360.f;
    color.rgb = HSVtoRGB(color.rgb);
    
    return color;
}
