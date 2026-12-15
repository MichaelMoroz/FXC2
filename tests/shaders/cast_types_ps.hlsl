// profile: ps_5_0
// render: 128 128 0.75 0
// (uint)v.x and (float)v.x, (float)v.y of one int vector: the vectorizer grouped the three casts into one uint3 cast, and
// the floats got the bits of the integers (vkd3d patch 69). A solver's contact kept its bodies' indices so, and looked
// them up with the same numbers as uint.
cbuffer C { float2 resolution; float k; float pad; };

float4 main(float4 pos : SV_Position) : SV_Target
{
    float2 uv = pos.xy / resolution;
    int3 v = int3(uv.x * 40.0, uv.y * 30.0 - 10.0, k * 8.0);
    uint i = (uint)v.x;
    float2 f = float2((float)v.x, (float)v.y);
    float g = (i & 4u) != 0u ? 1.0 : -1.0;
    return float4(f * 0.01, g * (float)(i >> 2), (float)v.z);
}
