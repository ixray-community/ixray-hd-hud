uniform float4 screen_res;
uniform float4 actor_fx;
uniform float4 actor_fx_params[3];

float4 RadiationSeed(float Slot, float Cycle)
{
	float4 Key = frac(float4(Slot, Cycle, Slot + Cycle, Slot - Cycle) * float4(0.1031f, 0.11369f, 0.13787f, 0.09987f));
	Key += dot(Key, Key.wxyz + 19.19f);
	return frac((Key + Key.yzwx) * Key.zwxy);
}

float3 RadiationLight(float2 Uv)
{
	float4 Timing = actor_fx_params[0];
	float4 Spark = actor_fx_params[1];
	float4 Trail = actor_fx_params[2];
	float Intensity = saturate(actor_fx.x);

	float2 Screen = Uv * 2.0f - 1.0f;
	bool Side = abs(Screen.x) > abs(Screen.y);
	float2 Plane = Side ? Screen : Screen.yx;
	float Sector = floor(clamp(16.0f * (1.0f + Plane.y / max(abs(Plane.x), 0.001f)), 0.0f, 31.0f));
	float Slot = Sector + (Plane.x < 0.0f ? 32.0f : 0.0f) + (Side ? 1.0f : 65.0f);

	float Duration = lerp(Timing.x, Timing.y, frac(Slot * 0.75487767f));
	float Cycle = timers.x / max(Duration, 0.01f) + frac(Slot * 0.61803399f);
	float Phase = frac(Cycle);
	float4 Seed = RadiationSeed(Slot, floor(Cycle));

	float Range = sqrt(0.04f + 0.96f * Seed.y);
	float Offset = (Sector - 15.5f) * Range + (Seed.x - 0.5f) * (Range - 0.2f);
	float2 Anchor = float2(Range, Offset / 16.0f);
	float Edge = smoothstep(0.18f, 0.76f, abs(Side ? Anchor.x : Anchor.y));
	float Density = Intensity * Timing.z * lerp(0.25f, 1.0f, Edge);
	float Visibility = saturate((Density - Seed.z) * 32.0f);

	[branch]
	if (Visibility <= 0.0f)
	{
		return 0.0f;
	}

	const float AnchorPhase = 0.55f;
	const float FlightEnd = 0.75f;
	float Nearness = Seed.w * Seed.w;
	float Speed = lerp(Trail.x, Trail.y, frac(Seed.x * 17.0f + Seed.y * 31.0f));
	Speed = clamp(Speed * Nearness * Nearness * Nearness, 0.002f, 1.0f);
	float Scale = 1.0f / (1.0f + Speed * (AnchorPhase - Phase));

	float Pixel = 1080.0f * screen_res.w;
	float2 Extent = (Side ? screen_res.xy : screen_res.yx) * (0.5f * Pixel);
	float2 Position = float2(abs(Plane.x), Plane.y) * Extent;
	float2 Ray = Anchor * Extent;
	float2 Delta = Position - Ray * Scale;
	float Radius = max(lerp(Spark.x, Spark.y, Nearness) * Scale, 0.55f * Pixel);
	float Distance2 = dot(Delta, Delta) / (Radius * Radius);
	float3 Light = 0.0f;

	[branch]
	if (Distance2 < 25.0f && Phase < FlightEnd)
	{
		float Life = smoothstep(0.0f, 0.14f, Phase) * (1.0f - smoothstep(0.48f, FlightEnd, Phase));
		float3 Warm = lerp(float3(1.0f, 0.24f, 0.10f), float3(1.0f, 0.91f, 0.42f), smoothstep(0.06f, 0.24f, Phase));
		float3 Tint = lerp(float3(1.0f, 0.99f, 0.94f), Warm, smoothstep(0.55f, 0.90f, Seed.w));
		float Core = exp2(-Distance2);
		float Halo = Spark.w * exp2(-0.16f * Distance2);
		Light = lerp(Tint, 1.0f, Core * 0.35f) * Core + Tint * Halo;
		Light *= Life * (1.0f + Timing.w * saturate(actor_fx.w));
	}

	[branch]
	if (Seed.w > 1.0f - Trail.w && Intensity > 0.10f)
	{
		float BaseDistance = length(Ray);
		float2 Direction = Ray / BaseDistance;
		float Along = dot(Position, Direction);
		float Across = dot(Position, float2(-Direction.y, Direction.x));
		float Arrival = AnchorPhase + (1.0f - BaseDistance / max(Along, 1.0f)) / Speed;
		float Age = (Phase - Arrival) / (1.0f - FlightEnd);

		[branch]
		if (Age >= 0.0f && Age < 1.0f && abs(Across) < 3.0f * max(Trail.z, Pixel))
		{
			float Path = Along * lerp(0.08f, 0.23f, Seed.x);
			float2 Noise = frac((floor(Path) + float2(0.0f, 1.0f)) * 0.1031f + Seed.y);
			Noise *= Noise + 33.33f;
			Noise = frac(Noise * Noise * 2.0f);
			float Grain = lerp(Noise.x, Noise.y, smoothstep(0.0f, 1.0f, frac(Path)));

			float Width = Trail.z * (1.0f - 0.72f * Age);
			float Width2 = Width * Width + 0.16f * Pixel * Pixel;
			float Trace = exp2(-Across * Across / Width2) * Width * rsqrt(Width2);
			Trace *= smoothstep(0.0f, 0.12f, Arrival) * (1.0f - smoothstep(0.68f, FlightEnd, Arrival));
			Trace *= (1.0f - Age) * (0.08f + 0.48f * Grain * Grain);
			float Strength = smoothstep(1.0f - Trail.w, 1.0f, Seed.w) * smoothstep(0.10f, 0.80f, Intensity);
			Light += lerp(float3(1.0f, 0.94f, 0.65f), float3(0.58f, 0.86f, 0.68f), Age) * (Trace * Strength);
		}
	}

	return Light * (Visibility * Spark.z);
}
