#include "common.hlsli"

uniform float4 screen_res;
uniform float4 actor_fx;
uniform float4 actor_fx_params[6];

static const float RadiationBaseHeight = 1080.0f;
static const float RadiationDotCell = 4.0f;
static const float RadiationStreakHeight = 6.0f;

float RadiationHash21(float2 Value)
{
    float3 P = frac(Value.xyx * 0.1031f);
    P += dot(P, P.yzx + 33.33f);
    return frac((P.x + P.y) * P.z);
}

float4 RadiationHash42(float2 Value)
{
    float4 P = frac(Value.xyxy * float4(0.1031f, 0.1030f, 0.0973f, 0.1099f));
    P += dot(P, P.wzxy + 33.33f);
    return frac((P.xxyz + P.yzzw) * P.zywx);
}

float3 RadiationSample(float2 Uv)
{
    return tex2Dlod(s_image, float4(Uv, 0.0f, 0.0f)).rgb;
}

float RadiationDot(float2 Pixel, float Frame, float Probability)
{
    float2 Cell = floor(Pixel / RadiationDotCell);
    float4 Seed = RadiationHash42(Cell + Frame * float2(17.13f, 31.7f));

    [branch]
    if (Seed.x >= Probability)
    {
        return 0.0f;
    }

    float2 Center = (Cell + 0.3f + 0.4f * Seed.yz) * RadiationDotCell;
    float Radius = lerp(0.55f, 1.5f, Seed.w * Seed.w);
    float Brightness = lerp(0.55f, 1.0f, frac(Seed.x / max(Probability, 0.00001f)));
    return saturate(1.0f - length(Pixel - Center) / Radius) * Brightness;
}

float RadiationStreak(float2 Pixel, float Frame, float Probability, float Length)
{
    float2 CellSize = float2(Length, RadiationStreakHeight);
    float2 Cell = floor(Pixel / CellSize);
    float4 Seed = RadiationHash42(Cell * float2(1.7f, 2.3f) + Frame * float2(7.31f, 13.9f) + 101.0f);

    [branch]
    if (Seed.x >= Probability)
    {
        return 0.0f;
    }

    float2 Local = Pixel - Cell * CellSize;
    float StartX = Seed.y * 0.3f * Length;
    float EndX = Length * lerp(0.6f, 1.0f, Seed.z);
    float Slope = (Seed.w - 0.5f) * 4.0f / Length;
    float LineY = RadiationStreakHeight * 0.5f + Slope * (Local.x - Length * 0.5f);
    float Along = saturate((Local.x - StartX) / max(EndX - StartX, 1.0f));
    float Inside = step(StartX, Local.x) * step(Local.x, EndX);
    float Taper = 0.5f + 0.5f * sin(Along * 3.14159265f);
    float Brightness = lerp(0.55f, 1.0f, frac(Seed.x / max(Probability, 0.00001f)));
    return saturate(1.0f - abs(Local.y - LineY) / 0.9f) * Inside * Taper * Brightness;
}

float4 main(p_shadow I) : COLOR
{
    float Intensity = saturate(actor_fx.x);
    float Flash = saturate(actor_fx.w);
    float4 Spark = actor_fx_params[0];
    float4 Sparks = actor_fx_params[1];
    float4 Nausea = actor_fx_params[2];
    float4 Edges = actor_fx_params[3];
    float4 Extra = actor_fx_params[4];
    float4 Focus = actor_fx_params[5];
    float Time = timers.x;

    float Frame = floor(Time * max(Extra.y, 1.0f));
    float2 Uv = I.tc0;
    float2 Delta = Uv - 0.5f;

    float2 EdgeUv = abs(Delta) * 2.0f;
    float2 EdgeUv2 = EdgeUv * EdgeUv;
    float EdgeShape = sqrt(sqrt(dot(EdgeUv2, EdgeUv2)));
    float Radial = lerp(Focus.x, Focus.y, smoothstep(Focus.z, max(Focus.w, Focus.z + 0.01f), EdgeShape));

    float NauseaWeight = saturate((Intensity - Nausea.x) / max(1.0f - Nausea.x, 0.001f));
    float2 Wave = float2(sin(Uv.y * 7.0f + Time * Nausea.z), sin(Uv.x * 5.0f - Time * Nausea.z * 0.83f));
    Uv += Wave * Nausea.y * NauseaWeight * Radial * screen_res.zw;

    float2 Kick = RadiationHash42(float2(Frame, 3.7f)).xy - 0.5f;
    Uv += Kick * Extra.z * 40.0f * Flash * screen_res.zw;

    float EdgeMask = smoothstep(Edges.z, Edges.z + max(Edges.w, 0.01f), EdgeShape) * Intensity;

    float3 Color;

    [branch]
    if (EdgeMask > 0.001f)
    {
        float2 Offset = Delta * 2.0f * Edges.y * EdgeMask * screen_res.zw;
        Color.r = RadiationSample(Uv + Offset).r;
        Color.g = RadiationSample(Uv).g;
        Color.b = RadiationSample(Uv - Offset).b;
    }
    else
    {
        Color = RadiationSample(Uv);
    }

    float Luma = dot(Color, float3(0.299f, 0.587f, 0.114f));
    float3 Flat = lerp(Luma.xxx, Color, 0.6f) * 0.8f + 0.06f;
    Color = lerp(Color, Flat, saturate(Nausea.w * NauseaWeight * Radial));

    float3 Green = Color * float3(0.78f, 1.04f, 0.72f) + float3(0.0f, 0.015f, 0.0f);
    Color = lerp(Color, Green, Edges.x * EdgeMask);
    Color *= 1.0f + Extra.z * Flash * Radial;

    float2 Pixel = (floor(I.tc0 * screen_res.xy) + 0.5f) * (RadiationBaseHeight / max(screen_res.y, 1.0f));

    float Grain = RadiationHash21(Pixel + Frame * float2(19.19f, 7.77f)) - 0.5f;
    Color += Grain * Extra.x * Intensity * Radial;

    float Density = Sparks.x * pow(Intensity, 1.5f) * (1.0f + Sparks.y * Flash) * Radial;

    [branch]
    if (Density > 0.0f)
    {
        float StreakChance = Density * Sparks.z;
        float SparkValue = RadiationDot(Pixel, Frame, Density);
        SparkValue = max(SparkValue, RadiationStreak(Pixel, Frame, StreakChance, Sparks.w));
        SparkValue = max(SparkValue, RadiationStreak(Pixel.yx, Frame + 0.5f, StreakChance, Sparks.w));

        float3 SparkColor = lerp(Spark.rgb, 1.0f, SparkValue * SparkValue);
        Color += SparkColor * SparkValue * Spark.a * (1.0f + 0.6f * Flash);
    }

    return float4(max(Color, 0.0f), 1.0f);
}
