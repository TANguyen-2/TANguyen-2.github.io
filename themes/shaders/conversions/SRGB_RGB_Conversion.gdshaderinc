// sRGB to linear RGB Conversion Function - Source:
// https://stackoverflow.com/questions/15408522/rgb-to-xyz-and-lab-colours-conversion
vec3 SRGBtoRGB(vec3 srgb)
{
    for (int i = 0; i < 3; ++i)
    {
        if (srgb[i] <= 0.04045f)
        {
            srgb[i] = srgb[i] / 12.92f;
        }
        else
        {
            srgb[i] = pow((srgb[i] + 0.055f) / 1.055f, 2.4f);
        }
    }

    return srgb;
}


// sRGB to linear RGB Conversion Function - Source:
// http://brucelindbloom.com/index.html?Math.html
vec3 RGBtoSRGB(vec3 rgb)
{
    for (int i = 0; i < 3; ++i)
    {
        if (rgb[i] <= 0.0031308)
        {
            rgb[i] = 12.92 * rgb[i];
        }
        else
        {
            rgb[i] = 1.055f * pow(rgb[i], 1.f / 2.4f) - 0.055f;
        }
    }
    return rgb;
}