#include "common.hlsli"

float3 BleedSample(float2 Uv)
{
	return tex2Dlod(s_image, float4(Uv, 0.0f, 0.0f)).rgb;
}

#include "shared\actor_fx_bleeding.hlsli"

float4 main(p_shadow I) : COLOR
{
	return BleedVision(I.tc0);
}
