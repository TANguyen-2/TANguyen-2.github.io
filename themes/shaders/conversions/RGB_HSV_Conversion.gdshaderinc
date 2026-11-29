// Linear RGB to HSV Conversion Function - Source:
// https://www.rapidtables.com/convert/color/rgb-to-hsv.html
vec3 RGBtoHSV(vec3 rgb)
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
    
    float v = max_val;
    float delta = max_val - min_val;
    float s;
    if (v > 0.f)
    {
        s = delta / v;
    }
    else
    {
        return vec3(0.f);
    }
    
    float h;
    switch (max_i)
    {
        case 0:
            h = (rgb.g - rgb.b) / delta;
            break;
        case 1:
            h = 2.f + (rgb.b - rgb.r) / delta;
            break;
        case 2:
            h = 4.f + (rgb.r - rgb.g) / delta;
            break;
    }
    h *= 60.f;
    if (h < 0.f) h += 360.f;

    return vec3(h, s, v);
}


// HSV to Linear RGB Conversion Function - Source:
// https://www.rapidtables.com/convert/color/hsv-to-rgb.html
vec3 HSVtoRGB(vec3 hsv)
{
    if (hsv.y <= 0.00001f || hsv.z <= 0.00001f)
    {
        return vec3(hsv.z);
    }
    
    // Chroma - the largest colour component.
    float c = hsv.z * hsv.y;
    // The second largest colour component.
    float x = c * (1.f - abs(mod(hsv.x / 60.f, 2.f) - 1.f));
    // Lightness additive value.
    float m = hsv.z - c * 0.5f;
      
    hsv.x = mod(hsv.x, 360.f);
    if (hsv.x < 0.f) hsv.x += 360.f;
    
    if (hsv.x < 60.f)
    {
        return vec3(c + m, x + m, m);
    }
    else if (hsv.x < 120.f)
    {
        return vec3(x + m, c + m, m);
    }
    else if (hsv.x < 180.f)
    {
        return vec3(m, c + m, x + m);
    }
    else if (hsv.x < 240.f)
    {
        return vec3(m, x + m, c + m);
    }
    else if (hsv.x < 300.f)
    {
        return vec3(x + m, m, c + m);
    }
    else
    {
        return vec3(c + m, m, x + m);
    }
}