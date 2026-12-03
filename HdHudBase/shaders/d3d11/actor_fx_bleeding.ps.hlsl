#include "common.hlsli"

uniform float4 screen_res;
uniform float4 actor_fx;
uniform float4 actor_fx_params[4];

float BleedHash11(float Value)
{
    Value = frac(Value * 0.1031f);
    Value *= Value + 33.33f;
    Value *= Value + Value;
    return frac(Value);
}

float BleedValue1D(float Time)
{
    float Cell = floor(Time);
    float Fraction = frac(Time);
    float Blend = Fraction * Fraction * (3.0f - 2.0f * Fraction);
    return lerp(BleedHash11(Cell), BleedHash11(Cell + 1.0f), Blend);
}

float BleedHeartBeat(float Phase)
{
    float Lub = (Phase - 0.04f) / 0.045f;
    float LubWrap = (Phase - 1.04f) / 0.045f;
    float Dub = (Phase - 0.30f) / 0.065f;
    return saturate(exp(-Lub * Lub) + exp(-LubWrap * LubWrap) + exp(-Dub * Dub) * 0.6f);
}

float3 BleedSample(float2 Uv)
{
    return s_image.SampleLevel(smp_rtlinear, Uv, 0.0f).rgb;
}

float4 main(PSInputFullscreen I) : SV_Target
{
    float Intensity = saturate(actor_fx.x);
    float4 Blood = actor_fx_params[0];
    float4 Tunnel = actor_fx_params[1];
    float4 Vision = actor_fx_params[2];
    float4 Faint = actor_fx_params[3];

    float Beat = BleedHeartBeat(actor_fx.z) * Intensity;

    float2 Delta = I.texcoord - 0.5f;
    float2 EdgeUv = abs(Delta) * 2.0f;
    float2 EdgeUv2 = EdgeUv * EdgeUv;
    float EdgeShape = sqrt(sqrt(dot(EdgeUv2, EdgeUv2)));

    float TunnelStart = Tunnel.x * (1.0f - Tunnel.z * Intensity) - Beat * Tunnel.w;
    float Edge = smoothstep(TunnelStart, TunnelStart + max(Tunnel.y, 0.01f), EdgeShape);

    float3 Color = BleedSample(I.texcoord);

    float BlurPixels = Vision.x * Edge * Intensity * (1.0f + Vision.y * Beat);

    [branch]
    if (BlurPixels > 0.3f)
    {
        float2 Step = screen_res.zw * BlurPixels;
        float3 Blurred = Color;
        Blurred += BleedSample(I.texcoord + Step * float2(1.0f, 0.0f));
        Blurred += BleedSample(I.texcoord + Step * float2(0.5f, 0.866f));
        Blurred += BleedSample(I.texcoord + Step * float2(-0.5f, 0.866f));
        Blurred += BleedSample(I.texcoord + Step * float2(-1.0f, 0.0f));
        Blurred += BleedSample(I.texcoord + Step * float2(-0.5f, -0.866f));
        Blurred += BleedSample(I.texcoord + Step * float2(0.5f, -0.866f));
        Color = lerp(Color, Blurred / 7.0f, saturate(Edge * 1.5f));
    }

    float Luma = dot(Color, float3(0.299f, 0.587f, 0.114f));
    float ShadowWeight = 1.0f - smoothstep(0.02f, 0.45f, Luma);
    float3 Drained = lerp(Luma.xxx, Luma * Blood.rgb, ShadowWeight * Blood.a);
    Drained = Drained / (1.0f + Drained * Vision.w * Intensity);

    float Drain = saturate(Intensity * (0.25f + 0.75f * Edge));
    Color = lerp(Color, Drained, Drain);

    Color *= 1.0f - saturate(Edge * Intensity * Vision.z * (0.7f + 0.6f * Beat));
    Color *= 1.0f - Beat * 0.06f;

    float FaintWeight = saturate((Intensity - Faint.x) / max(1.0f - Faint.x, 0.001f));

    [branch]
    if (FaintWeight > 0.0f)
    {
        float Dip = smoothstep(0.68f, 0.95f, BleedValue1D(timers.x * Faint.y + 13.0f)) * FaintWeight * Faint.z;
        Color *= 1.0f - Dip * (0.6f + 0.4f * Edge);
    }

    return float4(max(Color, 0.0f), 1.0f);
}
