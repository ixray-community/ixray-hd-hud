#include "common.hlsli"

uniform float4 screen_res;
uniform float4 actor_fx;
uniform float4 actor_fx_params[4];

float ToxHash11(float Value)
{
    Value = frac(Value * 0.1031f);
    Value *= Value + 33.33f;
    Value *= Value + Value;
    return frac(Value);
}

float ToxValue1D(float Time)
{
    float Cell = floor(Time);
    float Fraction = frac(Time);
    float Blend = Fraction * Fraction * (3.0f - 2.0f * Fraction);
    return lerp(ToxHash11(Cell), ToxHash11(Cell + 1.0f), Blend);
}

float3 ToxSample(float2 Uv)
{
    return s_image.SampleLevel(smp_rtlinear, Uv, 0.0f).rgb;
}

float4 main(PSInputFullscreen I) : SV_Target
{
    float Intensity = saturate(actor_fx.x);
    float Flash = saturate(actor_fx.w);
    float4 Double = actor_fx_params[0];
    float4 Tint = actor_fx_params[1];
    float4 Wave = actor_fx_params[2];
    float4 Stage = actor_fx_params[3];
    float Time = timers.x;

    float WaveGate = smoothstep(Stage.x, Stage.x + 0.3f, Intensity);
    float Nausea = smoothstep(Wave.y, 1.0f, ToxValue1D(Time * Wave.x * (0.4f + Intensity) + 7.0f)) * WaveGate;
    Nausea = max(Nausea, Flash);

    float2 Delta = I.texcoord - 0.5f;
    float2 EdgeUv = abs(Delta) * 2.0f;
    float2 EdgeUv2 = EdgeUv * EdgeUv;
    float EdgeShape = sqrt(sqrt(dot(EdgeUv2, EdgeUv2)));
    float Edge = smoothstep(0.35f, 1.1f, EdgeShape);

    float PixelScale = screen_res.y / 1080.0f;
    float2 Sway = float2(sin(Time * 0.9f + I.texcoord.y * 3.1f), cos(Time * 0.7f + I.texcoord.x * 2.3f));
    float2 Uv = I.texcoord + Sway * Wave.w * Nausea * PixelScale * screen_res.zw;

    float3 Color = ToxSample(Uv);

    float Orbit = Time * Double.w;
    float GhostPixels = (Double.x * Intensity + Double.y * Nausea) * PixelScale;
    float2 GhostOffset = float2(cos(Orbit), sin(Orbit * 1.3f) * 0.6f) * GhostPixels * screen_res.zw;
    float Heavy = saturate((Intensity - Stage.y) / max(1.0f - Stage.y, 0.001f));

    [branch]
    if (GhostPixels > 0.5f)
    {
        float3 Ghost = ToxSample(Uv + GhostOffset);
        Ghost = lerp(Ghost, Ghost.gbr, Stage.w);
        Color = lerp(Color, Ghost, Double.z * saturate(Intensity * 1.5f + Nausea));

        [branch]
        if (Heavy > 0.0f)
        {
            float3 Smear = ToxSample(Uv - GhostOffset * 1.5f);
            Color = lerp(Color, Smear, Edge * Heavy * 0.45f);
        }
    }

    float Luma = dot(Color, float3(0.299f, 0.587f, 0.114f));
    Color = max(lerp(Luma.xxx, Color, 1.0f + Tint.a * 0.5f * Intensity), 0.0f);
    float Midtones = saturate(4.0f * Luma * (1.0f - Luma));
    Color *= lerp(float3(1.0f, 1.0f, 1.0f), Tint.rgb, Tint.a * Intensity * Midtones);

    Color *= 1.0f - Nausea * Wave.z * (0.4f + 0.6f * Edge);

    [branch]
    if (Heavy > 0.0f)
    {
        float Dip = smoothstep(0.7f, 0.95f, ToxValue1D(Time * 0.35f + 29.0f)) * Heavy * Stage.z;
        Color *= 1.0f - Dip * (0.5f + 0.5f * Edge);
    }

    return float4(Color, 1.0f);
}
