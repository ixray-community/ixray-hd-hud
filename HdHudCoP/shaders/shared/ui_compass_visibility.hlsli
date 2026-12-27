uniform float4 timers;

float4 main(float2 UV : TEXCOORD0, float4 Tint : COLOR0) : MOTION_TARGET
{
	float Alert = sqrt(smoothstep(0.015f, 0.98f, Tint.a));
	float X = abs(UV.x);
	float Along = X / (0.45f + 0.55f * Alert);
	float Fade = 1.0f - smoothstep(0.41f, 1.0f, Along);
	float Breath = sin(timers.x * 3.76991f - 2.2f * X);
	float Height = UV.y - 0.086f;
	float Mist = exp2(-17.0f * Height * Height);
	float Core = exp2(-180.0f * Height * Height);
	float2 GrainCell = floor(UV * float2(389.0f, 48.0f));
	float Dust = frac(52.982f * frac(dot(GrainCell, float2(0.06711f, 0.00584f))));
	float Scatter = 0.88f + 0.19f * Dust + 0.065f * Breath * Alert;
	float EdgeFade = smoothstep(0.0f, 0.09f, UV.y);
	float Flank = smoothstep(0.05f, 0.54f, Along);
	float Red = Alert * Fade * EdgeFade * Scatter * ((0.11f + 0.39f * Flank) * Mist + (0.41f + 0.06f * Flank) * Core);
	return float4(Tint.rgb, Red);
}
