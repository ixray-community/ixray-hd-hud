#include "common.hlsli"

float3 BleedSample(float2 Uv)
{
	return s_image.SampleLevel(smp_rtlinear, Uv, 0.0f).rgb;
}

#include "shared\actor_fx_bleeding.hlsli"

float4 main(PSInputFullscreen I) : SV_Target
{
	return BleedVision(I.texcoord);
}
