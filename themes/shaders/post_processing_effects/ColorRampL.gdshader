shader_type canvas_item;
#include "res://themes/shaders/conversions/RGB_HSL_Conversion.gdshaderinc"


uniform sampler2D color_ramp;


void fragment()
{
    COLOR = texture(TEXTURE, UV);
	COLOR.rgb = texture(color_ramp, vec2(RGBtoHSL(COLOR.rgb).z, 0.f)).rgb;
}
