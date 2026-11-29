// XYZ to L*A*B* Conversion Function - Source:
// https://stackoverflow.com/questions/15408522/rgb-to-xyz-and-lab-colours-conversion
vec3 XYZtoLAB(vec3 xyz)
{
    const vec3 ref = vec3(
        95.047f,
        100.000f,
        108.883f
    );
    
    const float e = 216.f / 24389.f;
    const float k = 24389.f / 27.f;
    
    // Observer= 2°, Illuminant= D65
    xyz /= ref;

    for (int i = 0; i < 3; ++i)
    {
        if (xyz[i] > e)
        {
            xyz[i] = pow(xyz[i], 1.f/ 3.f);
        }
        else
        {
            xyz[i] = (k * xyz[i] + 16.f) / 116.f;
        }
    }
    
    return vec3(
        116.f * xyz.y - 16.f,
        500.f * (xyz.x - xyz.y),
        200.f * (xyz.y - xyz.z)
    );
}


// L*A*B* to XYZ Conversion Function - Source:
// http://brucelindbloom.com/index.html?Math.html
vec3 LABtoXYZ(vec3 lab)
{
    const vec3 ref = vec3(
        95.047f,
        100.000f,
        108.883f
    );
    
    const float e = 216.f / 24389.f;
    const float k_inv = 27.f / 24389.f;
    const float ke = e / k_inv;
    
    vec3 xyz;
    
    xyz.y = (lab.x + 16.f) / 116.f;
    xyz.x = lab.y / 500.f + xyz.y;
    xyz.z = xyz.y - lab.z / 200.f;
    
    float xxx = pow(xyz.x, 3);
    float zzz = pow(xyz.z, 3);
    
    if (xxx > e)
    {
        xyz.x = xxx;
    }
    else
    {
        xyz.x = (116.f * xyz.x - 16.f) * k_inv;
    }
    
    if (lab.x > ke)
    {
        xyz.y = pow((lab.x + 16.f) / 116.f, 3);
    }
    else
    {
        xyz.y = lab.x * k_inv;
    }
    
    if (zzz > e)
    {
        xyz.z = zzz;
    }
    else
    {
        xyz.z = (116.f * xyz.z - 16.f) * k_inv;
    }
    return xyz;
}