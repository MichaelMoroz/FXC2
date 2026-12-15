// profile: ps_5_0
// render: 128 128 0.75 0
// An [unroll] loop inside an [unroll] loop whose bound is the outer loop's counter ("k < j"): the inner one is
// unrolled after the outer one, as FXC does it (vkd3d patch 68). Tried first it saw no constant bound and failed with
// E5032 at 1024 iterations. A packed lower triangle and its Cholesky factor, as a solver writes it.
cbuffer C { float2 resolution; float k; float pad; };

float4 main(float4 pos : SV_Position) : SV_Target
{
    float2 uv = pos.xy / resolution;
    float a[10], inv[4];
    int i, j, m;

    [unroll] for (i = 0; i < 10; ++i)
        a[i] = (i == 0 || i == 2 || i == 5 || i == 9) ? 4.0 + uv.x + float(i) * k : uv.y * 0.25 + float(i) * 0.01;

    [unroll] for (j = 0; j < 4; ++j)
    {
        int jj = j * (j + 1) / 2;
        float d = a[jj + j];
        [unroll] for (m = 0; m < j; ++m)
        {
            float u = a[jj + m];
            float l = u * inv[m];
            a[jj + m] = l;
            d -= l * u;
        }
        a[jj + j] = d;
        inv[j] = 1.0 / d;
        [unroll] for (i = j + 1; i < 4; ++i)
        {
            int ii = i * (i + 1) / 2;
            float u = a[ii + j];
            [unroll] for (m = 0; m < j; ++m)
                u -= a[ii + m] * a[jj + m];
            a[ii + j] = u;
        }
    }
    return float4(a[0], a[4], a[7] + a[8], inv[3]);
}
