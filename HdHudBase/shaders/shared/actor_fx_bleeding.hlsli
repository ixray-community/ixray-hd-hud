uniform float4 screen_res;
uniform float4 actor_fx;
uniform float4 actor_fx_params[3];

float BloodPulse(float Phase)
{
	float2 Time = frac(Phase - float2(0.0f, 0.28f));
	float2 Beat = smoothstep(0.0f, 0.055f, Time) * exp2(-Time * float2(13.0f, 10.0f));
	return saturate(dot(Beat, float2(1.54f, 0.66f)));
}

float4 BleedVision(float2 Uv)
{
	float4 Iris = actor_fx_params[0];
	float4 Vision = actor_fx_params[1];
	float4 Tint = actor_fx_params[2];
	float Loss = saturate(actor_fx.x);
	float Beat = BloodPulse(actor_fx.z);
	float Critical = smoothstep(Vision.w, 1.0f, Loss);
	float Sway = sin(timers.x * 1.54f + 0.48f * sin(timers.x * 2.67f));
	float Dim = Critical * smoothstep(-0.10f, 0.94f, Sway);

	float2 View = Uv * 2.0f - 1.0f;
	float2 Smears = sin(View * float2(9.0f, 7.0f) + View.yx * (3.0f + View * 5.0f));
	float Film = saturate(0.55f + dot(Smears, float2(0.25f, 0.34f)));
	float2 Axis = View * float2(0.96f, 1.0f + 0.17f * Dim);
	Axis.y += 0.026f * Loss * Sway;
	float Radius = length(Axis);
	float Aperture = Iris.x - Loss * (Iris.y + Iris.w * Beat) - 0.12f * Dim;
	float Edge = smoothstep(Aperture, Aperture + Iris.z, Radius + 0.18f * Loss * (Film - 0.5f));
	float Pressure = Loss * Edge * (0.74f + 0.26f * Beat) * (0.48f + 0.44f * Film);

	float3 Scene = BleedSample(Uv);
	float Blur = Pressure * Vision.z * (1.0f + 0.50f * Dim);
	[branch]
	if (Blur > 0.25f)
	{
		float2 Radial = View * float2(screen_res.y * screen_res.z, 1.0f);
		float2 Step = Radial * (Blur / 1080.0f);
		float3 Inner = BleedSample(Uv - Step);
		float3 Outer = BleedSample(Uv + Step);
		float3 Soft = (Inner + Outer + 2.0f * Scene) * 0.25f;
		Soft.rb = lerp(Soft.rb, float2(Inner.r, Outer.b), 0.24f * Critical);
		Scene = lerp(Scene, Soft, saturate(Pressure * 2.4f));
	}

	float Luma = dot(Scene, float3(0.299f, 0.587f, 0.114f));
	float Drain = saturate(Vision.x * (0.68f * Pressure + 0.32f * Loss * Loss) + 0.23f * Dim);
	float3 Color = lerp(Scene, Luma * float3(0.93f, 0.97f, 1.0f), Drain);
	Color = lerp(Color, Tint.rgb * (0.08f + Luma), Tint.w * Film * Pressure);
	Color *= 1.0f - Vision.y * Pressure;
	Color *= 1.0f - 0.05f * Loss * Beat - 0.22f * Dim;
	return float4(Color, 1.0f);
}
