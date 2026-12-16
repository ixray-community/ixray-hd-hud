#include "common.hlsli"

struct p_ui
{
    float2 tc0 : TEXCOORD0;
    float4 color : COLOR0;
};

float4 main(p_ui I) : COLOR
{
    float2 Position = (I.tc0 - 0.5f) * 2.0f;
    float Time = timers.x;
    float Inner = 0.56f;

    float2 Ellipse = float2(Position.x, (Position.y - 0.3f) * 2.6f);
    float Radius = length(Ellipse);

    float PhaseA = frac(Time * 0.55f);
    float PhaseB = frac(Time * 0.55f + 0.5f);
    float RingA = 1.0f - smoothstep(0.0f, 0.05f, abs(Radius - lerp(0.25f, 1.0f, PhaseA)));
    float RingB = 1.0f - smoothstep(0.0f, 0.05f, abs(Radius - lerp(0.25f, 1.0f, PhaseB)));
    float FadeA = (1.0f - PhaseA) * (1.0f - PhaseA);
    float FadeB = (1.0f - PhaseB) * (1.0f - PhaseB);
    float Sonar = (RingA * FadeA + RingB * FadeB) * (1.0f - smoothstep(0.9f, 1.0f, Radius));

    float Distance = abs(Position.x) + abs(Position.y);
    float Halo = exp(-((Distance - Inner) * 9.0f) * ((Distance - Inner) * 9.0f)) * (0.22f + 0.1f * sin(Time * 3.45f));
    Halo *= smoothstep(Inner - 0.06f, Inner, Distance);

    float Square = 1.0f - smoothstep(0.92f, 1.0f, max(abs(Position.x), abs(Position.y)));
    float Alpha = saturate(Sonar * 0.85f + Halo) * Square * I.color.a;
    Alpha *= saturate(tex2D(s_base, I.tc0).a + 1.0f);

    return float4(I.color.rgb, Alpha);
}
