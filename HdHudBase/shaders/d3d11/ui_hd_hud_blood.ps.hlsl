#include "common.hlsli"

Texture2D s_blood_mask;

float BloodMask(float2 Uv, float Lod)
{
	return s_blood_mask.SampleLevel(smp_linear, Uv, Lod).r;
}

float3 BloodNoise(float3 Uvw)
{
	return s_blue_noise.SampleLevel(smp_linear, Uvw, 0.0f).rgb;
}

float3 BloodScene(float2 Uv)
{
	return s_base.SampleLevel(smp_rtlinear, Uv, 0.0f).rgb;
}

#include "shared\ui_hd_hud_blood.hlsli"

float4 main(p_TL I) : SV_Target
{
	return BloodSplash(I.Tex0, I.Color);
}
