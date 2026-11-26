#include "common.hlsli"

float4 main(p_TL I) : SV_Target
{
    float4 Base = s_base.Sample(smp_base, I.Tex0);
    float Time = timers.x;
    float Breath = 0.5f + 0.5f * sin(Time * 2.2f);
    float Alpha = Base.a * lerp(0.78f, 1.0f, Breath);
    float3 Color = Base.rgb * (1.0f + 0.18f * Breath);
    return float4(Color * I.Color.rgb, Alpha * I.Color.a);
}
