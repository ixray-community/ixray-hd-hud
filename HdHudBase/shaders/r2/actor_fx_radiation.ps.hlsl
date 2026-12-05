#define RADIUM_LITE
#include "common.hlsli"

uniform float4 screen_res;
uniform float4 actor_fx;
uniform float4 actor_fx_params[9];

static const float3 RadiumWhite = float3(1.0f, 1.0f, 0.94f);
static const float3 RadiumYellow = float3(1.0f, 0.88f, 0.38f);
static const float3 RadiumGreen = float3(0.55f, 0.95f, 0.22f);
static const float3 RadiumEmerald = float3(0.06f, 0.72f, 0.42f);

float4 RadiumHash42(float2 Value)
{
    float4 P = frac(Value.xyxy * float4(0.1031f, 0.1030f, 0.0973f, 0.1099f));
    P += dot(P, P.wzxy + 33.33f);
    return frac((P.xxyz + P.yzzw) * P.zywx);
}

float RadiumEdge(float2 Screen, float4 Periphery)
{
    float2 Shape = Screen * float2(1.0f / (0.5f * screen_res.x * screen_res.w), 2.0f);
    float2 Shape2 = Shape * Shape;
    return smoothstep(Periphery.x, Periphery.y, sqrt(sqrt(dot(Shape2, Shape2))));
}

float3 RadiumTrailColor(float Along)
{
    float3 Color = lerp(RadiumEmerald, RadiumGreen, saturate(Along * 3.0f));
    Color = lerp(Color, RadiumYellow, saturate(Along * 3.0f - 1.0f));
    return lerp(Color, RadiumWhite, saturate(Along * 3.0f - 2.0f));
}

float3 RadiumSparks(float2 Pixel, float Cell, float2 RadiusRange, float Duration, float Density, float2 Envelope, float Salt, float4 Periphery, float Time, float Halo)
{
    float2 CellId = floor(Pixel / Cell);
    float2 Local = Pixel - CellId * Cell;
    float4 Slot = RadiumHash42(CellId + Salt);
    float Cycle = Time / (Duration * (0.7f + 0.6f * Slot.y)) + Slot.x;
    float Phase = frac(Cycle);
    float4 Spark = RadiumHash42(CellId * 1.37f + floor(Cycle) * 17.31f + Salt * 3.1f);

    float2 Screen = (CellId + 0.5f) * Cell / 1080.0f - float2(0.5f * screen_res.x * screen_res.w, 0.5f);
    float Edge = RadiumEdge(Screen, Periphery);
    float Weight = lerp(Periphery.z, 1.0f, Edge) * (1.0f + Periphery.w * Edge * Edge);

    float Radius = max(lerp(RadiusRange.x, RadiusRange.y, Spark.y * Spark.y), 0.45f);
    float Margin = RadiusRange.y * 4.0f;
    float2 Delta = Local - (Margin + Spark.zw * (Cell - 2.0f * Margin));
    float Distance2 = dot(Delta, Delta);

    float Life = smoothstep(0.0f, Envelope.x, Phase) * (1.0f - smoothstep(Envelope.x, Envelope.y, Phase));
    float Visible = step(Spark.x, Density * Weight) * Life * saturate(0.5f + 0.5f * Weight);

    float InvRadius2 = 1.0f / (Radius * Radius);
    float Core = exp(-Distance2 * InvRadius2);
    float Glow = exp(-Distance2 * InvRadius2 * 0.0625f);

    return (RadiumWhite * Core + lerp(RadiumYellow, RadiumWhite, Spark.w * 0.6f) * Glow * Halo) * Visible;
}

float3 RadiumStreaks(float Radius, float Angle, float Sectors, float Salt, float Time, float Density, float4 Streak, float4 Shape, float4 Gate)
{
    float Sector = floor(Angle * Sectors);
    float4 Slot = RadiumHash42(float2(Sector, Salt));
    float Cycle = Time / (Streak.z * (0.75f + 0.5f * Slot.y)) + Slot.x;
    float Phase = frac(Cycle);
    float4 Seed = RadiumHash42(float2(Sector * 1.37f + floor(Cycle) * 17.31f, Salt * 3.1f + 7.0f));

    float Lane = (Sector + 0.5f + (Seed.y - 0.5f) * 0.6f) / Sectors;
    float Turn = Angle - Lane;
    float Across = abs(Turn - round(Turn)) * 6.2831853f * Radius * 1080.0f;

    float Head = lerp(Shape.x, Shape.x * 1.6f, Seed.z) * exp2(Phase * Shape.y);
    float Tail = Head * (1.0f - Shape.z * (0.7f + 0.6f * Seed.w));
    float Along = (Radius - Tail) / max(Head - Tail, 1e-4f);
    float Inside = step(0.0f, Along) * step(Along, 1.0f);

    float Width = Shape.w * (0.6f + 0.8f * Along);
    float Line = exp(-(Across * Across) / (Width * Width)) * Inside * Along * Along;
    float HeadPixels = (Radius - Head) * 1080.0f;
    float Spot = exp(-(HeadPixels * HeadPixels + Across * Across) / (Shape.w * Shape.w * 2.5f));

    float Life = smoothstep(0.0f, 0.15f, Phase) * smoothstep(Gate.x, Gate.x + Gate.y, Head);
    float Visible = step(Seed.x, Density) * Life * Streak.y;

    return (RadiumTrailColor(saturate(Along)) * Line + RadiumWhite * Spot) * Visible;
}

float3 RadiumSample(float2 Uv)
{
    return tex2Dlod(s_image, float4(Uv, 0.0f, 0.0f)).rgb;
}

float4 main(p_shadow I) : COLOR
{
    float Intensity = saturate(actor_fx.x);
    float Flash = saturate(actor_fx.w);
    float4 Stages = actor_fx_params[0];
    float4 Density = actor_fx_params[1];
    float4 Sparks = actor_fx_params[2];
    float4 Sizes = actor_fx_params[3];
    float4 Bright = actor_fx_params[4];
    float4 Periphery = actor_fx_params[5];
    float4 Streak = actor_fx_params[6];
    float4 Shape = actor_fx_params[7];
    float4 Gate = actor_fx_params[8];

    float Time = timers.x;
    float SparkStage = smoothstep(Stages.x, Stages.y, Intensity);
    float StreakStage = smoothstep(Stages.z, Stages.w, Intensity);
    float Geiger = 1.0f + Flash * Sparks.z;

    float2 Pixel = (floor(I.tc0 * screen_res.xy) + 0.5f) * (1080.0f / screen_res.y);
    float SparkTime = Time * Sparks.w;

    float3 Emission = 0.0f;
    Emission += RadiumSparks(Pixel, 14.0f, Sizes.xy * 0.6f, 0.9f, Density.x * SparkStage * Geiger, float2(0.15f, 0.5f), 1.0f, Periphery, SparkTime, Sparks.y) * 0.6f;
    Emission += RadiumSparks(Pixel, 32.0f, Sizes.xy, 2.4f, Density.y * SparkStage, float2(0.25f, 0.95f), 5.0f, Periphery, SparkTime, Sparks.y);
    Emission += RadiumSparks(Pixel, 64.0f, Sizes.zw, 0.7f, Density.z * saturate(SparkStage + Flash) * Geiger, float2(0.04f, 0.35f), 9.0f, Periphery, SparkTime, Sparks.y) * (Bright.x + Flash * Bright.y);
    Emission *= Sparks.x;

    float StreakDensity = Streak.x * StreakStage * (1.0f + Flash * Streak.w);

    [branch]
    if (StreakDensity > 0.0f)
    {
        float2 Screen = (I.tc0 - 0.5f) * float2(screen_res.x * screen_res.w, 1.0f);
        float Radius = length(Screen);
        float Angle = atan2(Screen.y, Screen.x) / 6.2831853f + 0.5f;
#ifdef RADIUM_LITE
        float3 Streaks = RadiumStreaks(Radius, Angle, 96.0f, 1.0f, Time, StreakDensity * 1.6f, Streak, Shape, Gate);
#else
        float3 Streaks = RadiumStreaks(Radius, Angle, 72.0f, 1.0f, Time, StreakDensity, Streak, Shape, Gate);
        Streaks += RadiumStreaks(Radius, frac(Angle + 0.0037f), 113.0f, 2.0f, Time + 11.3f, StreakDensity, Streak, Shape, Gate);
#endif
        Emission += Streaks;
    }

    float3 Color = RadiumSample(I.tc0);
    Color += Emission * (1.0f - saturate(Color) * 0.5f);

    return float4(Color, 1.0f);
}
