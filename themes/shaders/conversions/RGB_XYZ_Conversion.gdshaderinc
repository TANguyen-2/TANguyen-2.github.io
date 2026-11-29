// Linear RGB to XYZ Conversion Function - Source:
// https://stackoverflow.com/questions/15408522/rgb-to-xyz-and-lab-colours-conversion
vec3 RGBtoXYZ(vec3 rgb)
{
    const mat3 sRGBtoXYZ_M = mat3(
        vec3(0.4124564f, 0.2126729f, 0.0193339f),
        vec3(0.3575761f, 0.7151522f, 0.1191920f),
        vec3(0.1804375f, 0.0721750f, 0.9503041f)
    );

    return sRGBtoXYZ_M * rgb;
}


// XYZ to Linear RGB Conversion Function - Source:
// http://brucelindbloom.com/index.html?Math.html
vec3 XYZtoRGB(vec3 xyz)
{
    const mat3 sRGBtoXYZ_M_inv = mat3(
        vec3(3.2404542f, -1.5371385f, -0.4985314f),
        vec3(-0.9692660f, 1.8760108f, 0.0415560f),
        vec3(0.0556434f, -0.2040259f, 1.0572252f)
    );
    return sRGBtoXYZ_M_inv * xyz;
}