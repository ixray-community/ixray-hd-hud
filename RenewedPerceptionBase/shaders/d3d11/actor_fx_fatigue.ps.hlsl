#include "common.hlsli"

uniform float4 screen_res;
uniform float4 actor_fx;
uniform float4 actor_fx_params[4];

static const int FatigueSamples = 8;

float4 main(PSInputFullscreen I) : SV_Target
{
    float Intensity = saturate(actor_fx.x);
    float4 Tunnel = actor_fx_params[0];
    float4 Motion = actor_fx_params[1];

    float2 Center = float2(0.5f, 0.5f);
    float2 Delta = I.texcoord - Center;
    float Aspect = screen_res.x * screen_res.w;
    float Radius = length(float2(Delta.x * Aspect, Delta.y));

    float Breath = sin(timers.x * Motion.z * 6.2831853f) * Motion.w * Intensity;
    float Focus = Tunnel.y * (1.0f - 0.35f * Intensity) * (1.0f + Breath);
    float Edge = smoothstep(Focus, Focus + max(Tunnel.z, 0.001f), Radius) * Intensity;

    float3 Color;
    [branch]
    if (Edge < 0.001f)
    {
        Color = s_image.SampleLevel(smp_rtlinear, I.texcoord, 0.0f).rgb;
    }
    else
    {
        float BlurAmount = Motion.x * Edge;
        float Shift = Motion.y * Edge;
        Color = 0.0f;

        [unroll]
        for (int Index = 0; Index < FatigueSamples; ++Index)
        {
            float Scale = 1.0f - BlurAmount * (float(Index) / float(FatigueSamples - 1));
            Color.r += s_image.SampleLevel(smp_rtlinear, Center + Delta * (Scale + Shift), 0.0f).r;
            Color.g += s_image.SampleLevel(smp_rtlinear, Center + Delta * Scale, 0.0f).g;
            Color.b += s_image.SampleLevel(smp_rtlinear, Center + Delta * (Scale - Shift), 0.0f).b;
        }

        Color /= float(FatigueSamples);

        float Luma = dot(Color, float3(0.299f, 0.587f, 0.114f));
        Color = lerp(Color, Luma.xxx, saturate(Tunnel.w * Edge));
        Color *= 1.0f - saturate(Tunnel.x * Edge);
    }

    return float4(Color, 1.0f);
}
