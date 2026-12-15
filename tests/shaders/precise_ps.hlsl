// profile: ps_5_0
// render: 128 128 0.5 0
// precise: all
// precise (vkd3d patch 68): every instruction a precise value depends on carries [precise], as under FXC, and none
// is fused into a mad, which a driver may evaluate fused. Through a function, a loop, a temporary that copy
// propagation removes, a condition, and a vector only partly precise ("return float4(lam, w)"). The return is
// declared precise too, which vkd3d refused (E5001).
cbuffer C { float2 resolution; float k; float pad; };

float scale(float x, float y)
{
    float t = x * y;
    return t + y;
}

precise float4 main(float4 pos : SV_Position) : SV_Target
{
    float2 uv = pos.xy / resolution;
    precise float d = uv.x * uv.y;
    d = d + k;
    float s = 0.0;
    for (int i = 0; i < 4; ++i)
    {
        float w = uv.x * float(i);
        s = s + w;
    }
    precise float3 lam = float3(d, scale(d, uv.y), s * k + uv.x);
    float w = uv.y * k + d;
    if (w > 0.5)
        w = w * 2.0 + 1.0;
    return float4(lam, w);
}
