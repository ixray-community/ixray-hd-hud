uniform float4 screen_res;

float BloodPrint(float2 Uv, float2 Tile, float Lod)
{
	float2 Edge = abs(Uv - 0.5f);
	float Inside = 1.0f - smoothstep(0.44f, 0.5f, max(Edge.x, Edge.y));
	float Density = BloodMask((Tile + clamp(Uv, 0.032f, 0.968f)) * 0.5f, Lod);
	return max(0.0f, Density - 0.012f) * Inside;
}

float BloodRun(float2 Local, float4 Seed, float Time, float Power)
{
	float Start = 0.22f + 0.52f * Seed.w;
	float Flow = smoothstep(Start, Start + 1.22f + 1.30f * Seed.x, Time);
	float Travel = (0.10f + 0.21f * Seed.z) * smoothstep(0.20f, 0.95f, Power) * Flow;

	[branch]
	if (Travel <= 0.0f || abs(Local.x) > 0.035f || Local.y < -0.02f || Local.y > Travel + 0.02f)
	{
		return 0.0f;
	}

	float Path = clamp(Local.y, 0.0f, Travel);
	float Bend = sin(Path * (28.0f + 17.0f * Seed.y));
	float Ridge = sin(Path * (94.0f + 72.0f * Seed.x) + 4.0f * Bend);
	float Offset = Local.x - (Seed.y - 0.5f) * (0.053f * Path + 0.008f * Bend) - 0.0006f * Ridge;
	float Radius = 0.0035f + 0.0045f * Seed.x;
	float Width = Radius * (0.38f + 0.15f * Ridge + 0.10f * Bend) + screen_res.w;
	float Trace = 1.0f - smoothstep(0.0f, Width, length(float2(Offset, Local.y - Path)));
	Trace *= (0.39f + 0.16f * Ridge) * (1.0f - 0.58f * smoothstep(0.0f, 0.16f, Travel - Path));
	float2 Tip = float2(Offset, 0.76f * (Local.y - Travel)) / Radius;
	Tip.x *= 1.0f - 0.25f * clamp(Tip.y, -1.0f, 1.0f);
	float Bead = 1.0f - smoothstep(0.15f, 1.36f, length(Tip));
	return max(0.78f * Bead, Trace) * smoothstep(0.0f, Radius, Travel);
}

float3 BloodDeposit(float2 Uv, float4 Event, float Age)
{
	float2 View = Uv * 2.0f - 1.0f;
	float Edge = dot(View, View);
	float Side = View.x < 0.0f ? -1.0f : 1.0f;
	float Strength = Event.b / 255.0f;
	float Bias = frac(dot(Event.rga, float3(0.11369f, 0.13787f, 0.23607f))) - 0.5f;
	float Impact = Event.a + 72.0f * Bias < 126.5f ? -1.0f : 1.0f;
	float4 Seed = frac(Event.rgaa * float4(0.1031f, 0.11369f, 0.13787f, 0.09987f) + Side * 0.193f);
	Seed += dot(Seed, Seed.wxyz + 19.19f);
	Seed = frac((Seed + Seed.yzwx) * Seed.zwxy);
	float Power = Side == Impact ? 0.38f + 0.62f * Strength : 0.56f * smoothstep(0.23f, 0.95f, Strength);
	float Time = Age - 0.042f * Seed.w;
	float Life = 3.25f + 1.60f * Power + 0.90f * Seed.z;
	float Fade = smoothstep(0.0f, 0.035f, Time) * (1.0f - smoothstep(0.42f * Life, Life, Time));

	[branch]
	if (Edge <= 0.10f || Power * Fade <= 0.0f)
	{
		return 0.0f;
	}

	float2 Position = float2((0.5f - abs(Uv.x - 0.5f)) * screen_res.x * screen_res.w, Uv.y);
	float2 Local = Position - float2(0.045f + 0.15f * Seed.x, 0.06f + 0.79f * Seed.y);
	float Span = 0.37f + 0.31f * Power + 0.16f * Seed.w;
	float Range = dot(Local, Local) / (Span * Span);

	[branch]
	if (Range >= 1.0f)
	{
		return 0.0f;
	}

	float2 Tile = floor(2.0f * frac((Event.a - 1.0f) * float2(0.5f, 0.25f)));
	Tile = Side == Impact ? Tile : 1.0f - Tile;
	float2 Anchor = lerp(float2(0.35f, 0.735f), float2(0.242f, 0.555f + 0.156f * Tile.x), Tile.y);
	float Flight = saturate(1.0f - Time / (0.09f + 0.08f * Seed.x));
	Flight *= Flight;
	float2 Fan = Local + Flight * float2(0.085f, 0.12f * (Seed.y - 0.5f));
	Fan.y *= Seed.y < 0.5f ? -1.0f : 1.0f;
	float Slice = (floor(Seed.z * 32.0f) + 0.5f) / 32.0f;
	float3 Grain = BloodNoise(float3(Seed.xy + Fan * (10.0f / 128.0f), Slice)) - 0.5f;
	Fan += Grain.xy * min(0.047f, 0.64f * length(Fan));
	float S, C;
	sincos(1.45f * (Seed.z - 0.5f), S, C);
	float2 Axis = float2(C * Fan.x - S * Fan.y, S * Fan.x + C * Fan.y) / Span;
	Axis.y *= 0.85f + 0.56f * Seed.x;
	float Lod = 1.08f + 0.68f * Seed.y + 0.92f * Flight;
	float2 SheetUv = Anchor + Axis * (1.0f + 0.28f * Flight);
	float Sheet = lerp(BloodPrint(SheetUv, Tile, Lod), BloodPrint(SheetUv, Tile, 3.8f), 0.22f);
	float Spray = 0.0f;
	[branch]
	if (Time < 2.50f)
	{
		float2 SprayUv = float2(Axis.x, -Axis.y) * (1.12f + 0.68f * Flight) + float2(0.24f + 0.26f * Flight, 0.36f);
		float2 SprayTile = float2(1.0f - Tile.x, step(0.28f, Seed.x));
		Spray = BloodPrint(SprayUv, SprayTile, Lod - 0.54f);
		Spray *= (0.45f + 0.32f * Seed.x) * (1.0f - smoothstep(0.58f, 2.50f, Time));
	}

	float Run = BloodRun(Local, Seed, Time, Power);
	float Depth = (Sheet + Spray) * (1.0f + 0.35f * Grain.z) + Run;
	float Mask = smoothstep(0.10f, 0.46f, Edge) * smoothstep(0.0f, 0.15f, abs(View.x));
	Mask *= 1.0f - smoothstep(0.58f, 1.0f, Range);
	float Opacity = (1.0f - exp2(-9.5f * Depth)) * Fade * Mask * sqrt(Power);
	float Height = (0.0032f * Depth + 0.0021f * Run) * Fade * Mask;
	return float3(Opacity, Depth * (0.68f + 0.55f * Power), Height);
}

float4 BloodSplash(float2 Uv, float4 Color)
{
	float4 Event = floor(Color * 255.0f + 0.5f);
	float Start = Event.r + Event.g / 256.0f;
	float Elapsed = timers.x - Start;
	float Age = max(0.0f, Elapsed - 256.0f * floor((Elapsed + 1.0f) / 256.0f));
	float3 Deposit = BloodDeposit(Uv, Event, Age);
	float2 Gradient = float2(ddx(Deposit.z), ddy(Deposit.z)) * screen_res.y;

	[branch]
	if (Deposit.x <= 0.0f)
	{
		return 0.0f;
	}

	float Wet = 1.0f - smoothstep(0.18f, 3.8f, Age);
	float3 Normal = normalize(float3(-Gradient, 1.0f));
	float2 Refract = Normal.xy * float2(screen_res.y * screen_res.z, 1.0f) * (0.0011f + 0.0036f * Wet);
	float3 Scene = BloodScene(Uv - Refract);
	float Light = sqrt(max(0.0f, dot(Scene, float3(0.299f, 0.587f, 0.114f))));
	float3 Pigment = lerp(float3(0.18f, 0.014f, 0.009f), float3(0.46f, 0.018f, 0.012f), Wet);
	float3 Transmission = exp2(-float3(2.6f, 12.0f, 10.5f) * Deposit.y);
	float3 Scatter = Pigment * (0.06f + 0.94f * Light) * exp2(-1.12f * Deposit.y);
	float3 Stain = lerp(Scatter, Scene, Transmission);
	float Glint = pow(saturate(dot(Normal, float3(-0.318f, -0.53f, 0.786f))), 22.0f);
	return float4(Stain + Light * Wet * Glint * 0.15f, Deposit.x);
}
