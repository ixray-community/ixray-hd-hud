#include "common.hlsli"
#include "shared\actor_fx_radiation.hlsli"

float4 main(p_shadow I) : COLOR
{
	float3 Color = tex2Dlod(s_image, float4(I.tc0, 0.0f, 0.0f)).rgb;
	return float4(Color + RadiationLight(I.tc0), 1.0f);
}
