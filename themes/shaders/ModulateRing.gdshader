shader_type canvas_item;


uniform sampler2D modulate_gradient;
uniform float distance_from_centre_scale = 0.7071067811865475f;


varying vec4 modulate_color;

void vertex()
{
    modulate_color = COLOR;
}


void fragment()
{
    float distance_from_centre = length((UV - 0.5f) * 2.f);
    COLOR = COLOR * texture(
        modulate_gradient, vec2(
            distance_from_centre * distance_from_centre_scale,
            0.f
        )
    ) * modulate_color;
}

//void light() {
//	// Called for every pixel for every light affecting the CanvasItem.
//	// Uncomment to replace the default light processing function with this one.
//}
