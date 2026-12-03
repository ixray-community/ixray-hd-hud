#ifndef pda_glass_h_ixray_included
#define pda_glass_h_ixray_included

#include "metalic_roughness_light.hlsli"
#include "metalic_roughness_ambient.hlsli"

static const float kPdaLcdContrast = 1.10f;
static const float kPdaLcdVignette = 0.08f;

static const float kPdaGlassCurvature = 0.16f;
static const float kPdaGlassRoughness = 0.10f;
static const float kPdaGlassF0 = 0.02f;
static const float kPdaEnvBase = 0.012f;
static const float kPdaEnvFresnel = 0.35f;
static const float3 kPdaCoatingTint = float3(0.78f, 0.88f, 1.00f);

static const float kPdaStreakStrength = 0.030f;
static const float kPdaStreakSharpness = 38.0f;

static const float kPdaGlintStrength = 0.16f;
static const float kPdaGlintPower = 220.0f;
static const float kPdaHaloStrength = 0.030f;
static const float kPdaHaloPower = 24.0f;

static const float kPdaSmudgeBoost = 1.6f;
static const float kPdaScratchBoost = 1.2f;

static const float kPdaBezelShadow = 0.45f;
static const float kPdaBezelWidth = 0.022f;

static const float kPdaReflectionLimit = 0.20f;

float PdaHash(float2 p)
{
	return frac(sin(dot(p, float2(12.9898f, 78.233f))) * 43758.5453f);
}

float PdaNoise(float2 uv)
{
	float2 i = floor(uv);
	float2 f = frac(uv);
	f = f * f * (3.0f - 2.0f * f);

	float a = PdaHash(i);
	float b = PdaHash(i + float2(1.0f, 0.0f));
	float c = PdaHash(i + float2(0.0f, 1.0f));
	float d = PdaHash(i + float2(1.0f, 1.0f));

	return lerp(lerp(a, b, f.x), lerp(c, d, f.x), f.y);
}

float PdaSmudgeMask(float2 uv)
{
	float broad = PdaNoise(uv * float2(4.0f, 3.0f) + 8.0f);
	float detail = PdaNoise(uv * float2(13.0f, 11.0f) + 2.4f);
	float print = 1.0f - smoothstep(0.05f, 0.34f, length((uv - float2(0.82f, 0.76f)) * float2(1.2f, 1.0f)));
	float smudge = saturate(broad * 0.8f + detail * 0.35f - 0.55f);
	return saturate(smudge + print * detail * 0.6f);
}

float PdaScratchMask(float2 uv)
{
	float2 first = float2(dot(uv, float2(0.94f, 0.34f)), dot(uv, float2(-0.34f, 0.94f)));
	float2 second = float2(dot(uv, float2(0.64f, -0.77f)), dot(uv, float2(0.77f, 0.64f)));
	float a = smoothstep(0.78f, 0.96f, PdaNoise(first * float2(3.0f, 110.0f)));
	float b = smoothstep(0.82f, 0.97f, PdaNoise(second * float2(2.0f, 90.0f) + 17.0f));
	float patches = smoothstep(0.35f, 0.75f, PdaNoise(uv * 5.0f + 31.0f));
	return saturate(a + b) * patches;
}

float3 PdaGlassNormal(float2 uv, float3 N, float3 T, float3 B)
{
	float2 centered = uv - 0.5f;
	return normalize(N + (T * centered.x + B * centered.y) * kPdaGlassCurvature);
}

float3 PdaGlassLcd(float3 lcdGamma, float2 uv)
{
	float2 centered = (uv - 0.5f) * 2.0f;
	float vignette = 1.0f - saturate(dot(centered, centered) * 0.5f) * kPdaLcdVignette;
	float3 lcd = pow(saturate(lcdGamma), kPdaLcdContrast);
	return lcd * vignette;
}

float PdaBezelMask(float2 uv)
{
	float2 border = min(uv, 1.0f - uv);
	float horizontal = smoothstep(0.0f, kPdaBezelWidth, border.x);
	float top = smoothstep(0.0f, kPdaBezelWidth * 1.6f, uv.y);
	float bottom = smoothstep(0.0f, kPdaBezelWidth * 0.8f, 1.0f - uv.y);
	return lerp(1.0f - kPdaBezelShadow, 1.0f, horizontal * top * bottom);
}

float3 PdaEnvironment(float3 view, float3 normal, float hemi)
{
	float3 reflected = reflect(view, normal);
	float3 environment = max(0.0f, CompureSpecularIrradance(reflected, saturate(hemi), kPdaGlassRoughness));
	return environment * rcp(1.0f + environment);
}

float3 PdaStreak(float2 uv, float3 view, float3 normal, float3 environment)
{
	float3 reflected = reflect(view, normal);
	float sweep = uv.x * 0.62f + uv.y * 0.78f + reflected.x * 0.9f - reflected.y * 0.7f;
	float wide = sweep - 0.46f;
	float thin = sweep - 0.70f;
	float band = exp(-wide * wide * kPdaStreakSharpness) + 0.55f * exp(-thin * thin * kPdaStreakSharpness * 7.0f);
	float brightness = dot(environment, float3(0.299f, 0.587f, 0.114f));
	return kPdaCoatingTint * band * brightness * kPdaStreakStrength * 2.0f;
}

float3 PdaSunReflection(float3 view, float3 normal, float sun, float smudge, float scratch)
{
	float3 lightDir = normalize(mul((float3x3)m_V, L_sun_dir_w.xyz));
	float3 halfway = normalize(-view - lightDir);
	float NdotH = saturate(dot(normal, halfway));
	float facing = saturate(dot(normal, -lightDir));

	float glint = pow(NdotH, kPdaGlintPower) * kPdaGlintStrength;
	float halo = pow(NdotH, kPdaHaloPower) * kPdaHaloStrength;
	float dirty = halo * (smudge * kPdaSmudgeBoost + scratch * kPdaScratchBoost);

	float3 sunColor = max(0.0f, L_sun_color.xyz);
	sunColor *= rcp(max(1.0f, max(sunColor.r, max(sunColor.g, sunColor.b))));

	return sunColor * (glint + halo + dirty) * facing * saturate(sun);
}

float3 PdaGlassCompose(
	float3 lcdGamma,
	float2 uv,
	float3 Ngeom,
	float3 Tangent,
	float3 Binormal,
	float3 viewPos,
	float hemi,
	float sun)
{
	float3 view = viewPos * rcp(max(EPS_S, length(viewPos)));
	float3 normal = PdaGlassNormal(uv, Ngeom, Tangent, Binormal);
	float NdotV = saturate(abs(dot(normal, view)));
	float fresnel = kPdaGlassF0 + (1.0f - kPdaGlassF0) * pow(1.0f - NdotV, 5.0f);

	float smudge = PdaSmudgeMask(uv);
	float scratch = PdaScratchMask(uv);
	float3 environment = PdaEnvironment(view, normal, hemi);

	float3 reflection = environment * kPdaCoatingTint * (kPdaEnvBase + fresnel * kPdaEnvFresnel);
	reflection *= 1.0f + smudge * kPdaSmudgeBoost;
	reflection += PdaStreak(uv, view, normal, environment);
	reflection += PdaSunReflection(view, normal, sun, smudge, scratch);
	reflection = min(reflection, kPdaReflectionLimit);

	float3 lcd = PdaGlassLcd(lcdGamma, uv);
	float3 result = lcd + reflection * (1.0f - lcd);
	return saturate(result * PdaBezelMask(uv));
}

#endif
