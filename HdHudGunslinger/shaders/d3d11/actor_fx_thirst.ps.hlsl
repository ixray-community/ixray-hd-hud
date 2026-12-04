#include "common.hlsli"

uniform float4 screen_res;
uniform float4 actor_fx;
uniform float4 actor_fx_params[4];

float ThirstHash11(float Value)
{
    Value = frac(Value * 0.1031f);
    Value *= Value + 33.33f;
    Value *= Value + Value;
    return frac(Value);
}

float3 ThirstSample(float2 Uv)
{
    return s_image.SampleLevel(smp_rtlinear, Uv, 0.0f).rgb;
}

float4 main(PSInputFullscreen I) : SV_Target
{
    float Intensity = saturate(actor_fx.x);
    float4 Sun = actor_fx_params[0];
    float4 Dry = actor_fx_params[1];
    float4 Blink = actor_fx_params[2];
    float4 Haze = actor_fx_params[3];
    float Time = timers.x;

    float2 Delta = I.texcoord - 0.5f;
    float2 EdgeUv = abs(Delta) * 2.0f;
    float2 EdgeUv2 = EdgeUv * EdgeUv;
    float EdgeShape = sqrt(sqrt(dot(EdgeUv2, EdgeUv2)));

    float PixelScale = screen_res.y / 1080.0f;
    float HazeMask = smoothstep(0.45f, 1.05f, EdgeShape) * (0.6f + 0.4f * saturate(I.texcoord.y * 2.0f - 0.6f));
    float HazePhase = I.texcoord.y * 38.0f + Time * Haze.y;
    float2 HazeOffset = float2(sin(HazePhase) * cos(I.texcoord.x * 23.0f - Time * 0.8f), cos(HazePhase * 0.7f)) * Haze.x * PixelScale * HazeMask * Intensity;

    float3 Color = ThirstSample(I.texcoord + HazeOffset * screen_res.zw);

    float Luma = dot(Color, float3(0.299f, 0.587f, 0.114f));
    float Glare = smoothstep(Sun.x, 1.0f, Luma);
    Color += Color * Glare * Sun.y * Intensity;

    Color = lerp(Color, Luma * Dry.rgb, Dry.a * Intensity);
    Color *= 1.0f - Sun.z * Intensity * (1.0f - smoothstep(0.0f, 0.35f, Luma));

    float TemplePulse = pow(0.5f + 0.5f * sin(Time * Haze.w * 6.2831853f), 4.0f);
    float Temples = smoothstep(0.55f, 1.0f, EdgeUv.x);
    Color *= 1.0f - Temples * TemplePulse * Haze.z * Intensity;

    float BlinkGate = smoothstep(Blink.w, Blink.w + 0.3f, Intensity);

    [branch]
    if (BlinkGate > 0.0f)
    {
        float Cycle = Time * Blink.x * (0.5f + Intensity);
        float Cell = floor(Cycle);
        float Start = ThirstHash11(Cell + 3.0f) * 0.5f;
        float Sleep = step(ThirstHash11(Cell + 11.0f), (Intensity - Blink.w) * 0.4f);
        float Duration = Blink.y * (1.0f + 3.0f * Sleep);
        float BlinkTime = saturate((frac(Cycle) - Start) / Duration);
        float Lid = sin(3.14159265f * BlinkTime) * BlinkGate;
        Lid = saturate(Lid * (1.0f + Sleep));

        float LidY = EdgeUv.y + EdgeUv2.x * 0.18f;
        float Close = 1.0f - Lid * 1.1f;
        float Shut = smoothstep(Close, Close + 0.2f, LidY);
        Color *= 1.0f - saturate(Shut + Lid * 0.25f) * Blink.z;
    }

    return float4(max(Color, 0.0f), 1.0f);
}
