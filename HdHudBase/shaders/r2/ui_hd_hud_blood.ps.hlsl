#include "common.hlsli"

uniform sampler3D s_blue_noise;
uniform sampler2D s_blood_mask;

float BloodMask(float2 Uv, float Lod)
{
	return tex2Dlod(s_blood_mask, float4(Uv, 0.0f, Lod)).r;
}

float3 BloodNoise(float3 Uvw)
{
	return tex3Dlod(s_blue_noise, float4(Uvw, 0.0f)).rgb;
}

float3 BloodScene(float2 Uv)
{
	return tex2Dlod(s_base, float4(Uv, 0.0f, 0.0f)).rgb;
}

#include "shared\ui_hd_hud_blood.hlsli"

float4 main(float2 Uv : TEXCOORD0, float4 Color : COLOR0) : COLOR
{
	return BloodSplash(Uv, Color);
}
