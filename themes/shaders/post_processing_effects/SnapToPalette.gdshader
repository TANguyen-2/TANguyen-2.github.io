shader_type canvas_item;
#include "res://themes/shaders/conversions/SRGB_RGB_Conversion.gdshaderinc"
#include "res://themes/shaders/conversions/RGB_XYZ_Conversion.gdshaderinc"
#include "res://themes/shaders/conversions/XYZ_LAB_Conversion.gdshaderinc"


uniform sampler2D snap_palette;


varying vec4 modulate_color;

void vertex()
{
    modulate_color = COLOR;
}


float color_distance(vec4 a, vec4 b)
{
    vec4 lab_a = vec4(XYZtoLAB(RGBtoXYZ(a.xyz)), a.a);
    vec4 lab_b = vec4(XYZtoLAB(RGBtoXYZ(b.xyz)), b.a);
    vec4 displacement = lab_a - lab_b;
    return dot(displacement, displacement);
}


vec4 get_nearest_color_in_palette(sampler2D palette, vec4 color)
{
    vec4 nearest_color = color;
    float min_dist = 999.f;
    vec2 step_size = 1.f / vec2(textureSize(palette, 0));
    for (float v = step_size.y * 0.5f; v < 1.f; v += step_size.y)
    {
        for (float u = step_size.x * 0.5f; u < 1.f; u += step_size.x)
        {
            vec4 palette_color = texture(palette, vec2(u, v));
            float dist = color_distance(color, palette_color);
            if (dist < min_dist)
            {
                nearest_color = palette_color;
                min_dist = dist;
            }
        }
    }
    return nearest_color;
}


void fragment()
{
    vec4 snapped_color = get_nearest_color_in_palette(
        snap_palette, texture(TEXTURE, UV)
    );
    COLOR.rgb = snapped_color.rgb;
    COLOR.a *= snapped_color.a;
    COLOR *= modulate_color;
}
