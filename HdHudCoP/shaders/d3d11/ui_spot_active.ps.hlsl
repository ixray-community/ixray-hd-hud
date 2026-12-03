#include "common.hlsli"

float4 main(p_TL I) : SV_Target
{
    float2 Position = (I.Tex0 - 0.5f) * 2.0f;
    float Distance = abs(Position.x) + abs(Position.y);
    float Time = timers.x;
    float Inner = 0.56f;

    float PhaseA = frac(Time * 0.65f);
    float PhaseB = frac(Time * 0.65f + 0.5f);
    float RingA = 1.0f - smoothstep(0.0f, 0.045f, abs(Distance - lerp(Inner, 1.0f, PhaseA)));
    float RingB = 1.0f - smoothstep(0.0f, 0.045f, abs(Distance - lerp(Inner, 1.0f, PhaseB)));
    float FadeA = (1.0f - PhaseA) * (1.0f - PhaseA);
    float FadeB = (1.0f - PhaseB) * (1.0f - PhaseB);
    float Pulse = RingA * FadeA + RingB * FadeB;

    float Halo = exp(-((Distance - Inner) * 9.0f) * ((Distance - Inner) * 9.0f)) * (0.35f + 0.15f * sin(Time * 4.08f));
    Halo *= smoothstep(Inner - 0.06f, Inner, Distance);

    float Edge = 1.0f - smoothstep(0.92f, 1.0f, Distance);
    float Alpha = saturate(Pulse * 0.9f + Halo) * Edge * I.Color.a;
    Alpha *= saturate(s_base.Sample(smp_base, I.Tex0).a + 1.0f);

    return float4(I.Color.rgb, Alpha);
}
