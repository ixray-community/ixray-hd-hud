#include "common.hlsli"

struct p_ui
{
    float2 tc0 : TEXCOORD0;
    float4 color : COLOR0;
};

float4 main(p_ui I) : COLOR
{
    float4 Base = tex2D(s_base, I.tc0);
    float Time = timers.x;
    float Breath = 0.5f + 0.5f * sin(Time * 2.2f);
    float Alpha = Base.a * lerp(0.78f, 1.0f, Breath);
    float3 Color = Base.rgb * (1.0f + 0.18f * Breath);
    return float4(Color * I.color.rgb, Alpha * I.color.a);
}
