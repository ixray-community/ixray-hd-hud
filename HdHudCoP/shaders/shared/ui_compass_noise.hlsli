uniform float4 timers;

float4 main(float2 UV : TEXCOORD0, float4 Tint : COLOR0) : MOTION_TARGET
{
	float Power = sqrt(smoothstep(0.008f, 1.0f, Tint.a));
	float X = abs(UV.x);
	float Reach = 0.16f + 0.68f * Power;
	float Along = X / Reach;
	float Phase = 12.0f * Along - timers.x * 5.02655f;
	float Drift = sin(Phase + 0.51f * sin(Phase * 0.71f));
	float Spread = 1.0f - smoothstep(0.12f, 1.0f, Along);
	float Crest = 0.255f + 0.016f * Drift * Power;
	float Height = (UV.y - Crest) / (0.65f + 0.35f * Power);
	float Mist = exp2(-23.0f * Height * Height);
	float Core = exp2(-175.0f * Height * Height);
	float2 GrainCell = floor(UV * float2(268.0f, 48.0f));
	float Dust = frac(52.982f * frac(dot(GrainCell, float2(0.06711f, 0.00584f))));
	float Scatter = 0.81f + 0.23f * Dust + 0.10f * Drift;
	float Edge = smoothstep(0.0f, 0.15f, UV.y);
	float Alpha = Power * Spread * Edge * Scatter * (0.24f * Mist + 0.35f * Core);
	float Shade = exp2(-12.0f * (Height - 0.07f) * (Height - 0.07f));
	float Contrast = 0.20f * Power * Spread * Edge * Shade * (1.0f - Core);
	float Opacity = Alpha + Contrast;
	return float4(Tint.rgb * Alpha / max(Opacity, 0.0001f), Opacity);
}
