// Linear RGB to HSL Conversion Function - Source:
// https://www.niwa.nu/2013/05/math-behind-colorspace-conversions-rgb-hsl/
vec3 RGBtoHSL(vec3 rgb)
{
    int min_i = 0;
    int max_i = 0;
    float min_val = rgb.r;
    float max_val = rgb.r;
    for (int i = 1; i < 3; ++i)
    {
        if (rgb[i] < min_val)
        {
            min_i = i;
            min_val = rgb[i];
        }
        else if (rgb[i] > max_val)
        {
            max_i = i;
            max_val = rgb[i];
        }
    }
    
    // No saturation. --> Set hue and saturation to 0.
    // Luminance = min_val = max_val.
    if (abs(min_val - max_val) <= 0.00001f)
    {
        return vec3(0.f, 0.f, min_val);
    }
    
    float l = (min_val + max_val) * 0.5f;
    float max_s_min = max_val - min_val;
    float max_p_min = max_val + min_val;
    float s = max_s_min;
    if (l <= 0.5f)
    {
        s /= max_p_min;
    }
    else
    {
        s /= 2.f - max_p_min;
    }
    
    float h;
    switch (max_i)
    {
        case 0:
            h = (rgb.g - rgb.b) / max_s_min;
            break;
        case 1:
            h = 2.f + (rgb.b - rgb.r) / max_s_min;
            break;
        case 2:
            h = 4.f + (rgb.r - rgb.g) / max_s_min;
            break;
    }
    h *= 60.f;
    if (h < 0.f) h += 360.f;

    return vec3(h, s, l);
}


// HSL to Linear RGB Conversion Function - Source:
// https://www.rapidtables.com/convert/color/hsl-to-rgb.html
vec3 HSLtoRGB(vec3 hsl)
{
    if (hsl.y <= 0.00001f || hsl.z <= 0.00001f)
    {
        return vec3(hsl.z);
    }
    
    // Chroma - the largest colour component.
    float c = (1.f - abs(2.f * hsl.z - 1.f)) * hsl.y;
    // The second largest colour component.
    float x = c * (1.f - abs(mod(hsl.x / 60.f, 2.f) - 1.f));
    // Lightness additive value.
    float m = hsl.z - c * 0.5f;
      
    hsl.x = mod(hsl.x, 360.f);
    if (hsl.x < 0.f) hsl.x += 360.f;
    
    if (hsl.x < 60.f)
    {
        return vec3(c + m, x + m, m);
    }
    else if (hsl.x < 120.f)
    {
        return vec3(x + m, c + m, m);
    }
    else if (hsl.x < 180.f)
    {
        return vec3(m, c + m, x + m);
    }
    else if (hsl.x < 240.f)
    {
        return vec3(m, x + m, c + m);
    }
    else if (hsl.x < 300.f)
    {
        return vec3(x + m, m, c + m);
    }
    else
    {
        return vec3(c + m, m, x + m);
    }
}