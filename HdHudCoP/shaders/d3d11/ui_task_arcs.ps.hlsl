#include "common.hlsli"

float4 main(p_TL I) : SV_Target
{
    float2 Position = (I.Tex0 - 0.5f) * 2.0f;
    float4 Tint = I.Color;
    float Mask = s_base.Sample(smp_base, I.Tex0).a;
    float Radius = length(Position);
    float Phase = frac(timers.x * 0.55f);
    float Progress = Phase * (2.0f - Phase);
    float Wave = lerp(0.46f, 0.84f, Progress);
    float Gap = min(abs(Position.x), abs(Position.y)) - Radius * 0.49f;
    float Arcs = 1.0f - smoothstep(-0.018f, 0.018f, Gap);
    float Pixel = max(fwidth(Radius), 0.012f);
    float Dist = abs(Radius - Wave);
    float Line = 1.0f - smoothstep(0.0f, 1.35f * Pixel, Dist);
    float Glow = saturate(1.0f - Dist * 12.0f);
    float Fade = smoothstep(0.0f, 0.12f, Phase) * (1.0f - Progress);
    float Alpha = Arcs * Fade * (0.82f * Line + 0.18f * Glow * Glow);
    return float4(Tint.rgb, Alpha * Tint.a * Mask);
}
