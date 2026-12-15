// profile: ps_5_0
// render: 128 128 0.75 0
// The bits of a negated float: asuint(-x) & 0x7fffffff. Copy propagation moved the float mov's negation into the integer
// and, where "-" is the integer's negation (vkd3d patch 69); the result was nonsense for every x. A solver's rounding of
// forces (|x| / unit, then the exponent bits) went wrong in this way.
cbuffer C { float2 resolution; float k; float pad; };

float main(float4 pos : SV_Position) : SV_Target
{
    float2 uv = pos.xy / resolution;
    float x = (uv.x - 0.5) * 40.0 + k;
    float y = uv.y * 3.0 - 1.0;
    uint a = asuint(-x) & 0x7fffffffu;                 // |x|
    uint b = asuint(-abs(y)) >> 31;                    // 1 unless y is 0
    int c = (int)((a + 0x200000u) >> 22) - 254;        // the exponent, rounded
    return asfloat(a) + (float)b + (float)c * 0.125;
}
