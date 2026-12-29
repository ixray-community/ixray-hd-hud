#include "common.hlsli"
#include "shared\actor_fx_radiation.hlsli"

float4 main(PSInputFullscreen I) : SV_Target
{
	float3 Color = s_image.SampleLevel(smp_rtlinear, I.texcoord, 0.0f).rgb;
	return float4(Color + RadiationLight(I.texcoord), 1.0f);
}
