// A painted surface left alone for years (house_wear.gd puts it on the walls, ceilings and doors of the present-day
// house). The paint shows through grime (stain_tex, the decrepit wallpaper's stains), blotches, damp creeping up from
// the floor with a tide line, streaks running down from the ceiling, and on doors paint flaking off the wood
// (peel_tex). `wear` 0 is the clean paint, 1 the house as Daniel first finds it.
// Included by worn_wall.gdshader (cull_back) and worn_door.gdshader (cull_disabled, like the door paint).

uniform vec3 albedo_color : source_color = vec3(0.8);
uniform float roughness_value : hint_range(0.0, 1.0) = 0.9;
uniform float wear : hint_range(0.0, 1.0) = 1.0;
uniform sampler2D stain_tex : source_color, hint_default_white, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D peel_tex : source_color, hint_default_black, filter_linear_mipmap_anisotropic, repeat_enable;
// How far the stained texture replaces the paint: walls show the old stained paper itself (1), doors keep their
// paint, only grimy (lower).
uniform float paper : hint_range(0.0, 1.0) = 1.0;
// How much of the paint has flaked off (doors).
uniform float peel : hint_range(0.0, 1.0) = 0.0;
// Texture repeats per metre.
uniform float scale = 0.55;
// The yellowed grey the dirt pulls the paint towards.
uniform vec3 dirt : source_color = vec3(0.74, 0.68, 0.58);
// Storey height, for the damp at the foot of each floor's walls (ground floor at 0, upstairs at 3 m).
uniform float storey = 3.0;

varying vec3 local_pos;
varying vec3 local_normal;
varying vec3 world_pos;
varying vec3 world_normal;

void vertex() {
	local_pos = VERTEX;
	local_normal = NORMAL;
	world_pos = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	world_normal = normalize((MODEL_MATRIX * vec4(NORMAL, 0.0)).xyz);
}

float hash(vec2 p) {
	return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453);
}

float value_noise(vec2 p) {
	vec2 i = floor(p);
	vec2 f = fract(p);
	vec2 u = f * f * (3.0 - 2.0 * f);
	return mix(mix(hash(i), hash(i + vec2(1.0, 0.0)), u.x), mix(hash(i + vec2(0.0, 1.0)), hash(i + vec2(1.0, 1.0)), u.x), u.y);
}

float fbm(vec2 p) {
	return 0.5 * value_noise(p) + 0.3 * value_noise(p * 2.03 + 7.1) + 0.2 * value_noise(p * 4.1 + 3.7);
}

// Triplanar in the object's own space, so a door's flaking stays put while it swings.
vec3 triplanar(sampler2D tex, vec3 p, vec3 n) {
	vec3 w = pow(abs(n), vec3(4.0));
	w /= w.x + w.y + w.z;
	return texture(tex, p.zy).rgb * w.x + texture(tex, p.xz).rgb * w.y + texture(tex, p.xy).rgb * w.z;
}

void fragment() {
	vec3 p = local_pos * scale;
	vec3 paint = albedo_color;

	// The stained texture itself in the paint's colour (walls), or the paint marked by it around its own average (doors).
	vec3 stain = triplanar(stain_tex, p, local_normal);
	vec3 papered = stain * mix(vec3(0.7), paint, 0.5) * 1.1;
	vec3 grimy = paint * clamp(1.0 + (stain / vec3(0.45, 0.42, 0.38) - 1.0) * 1.6, vec3(0.2), vec3(1.4)) * dirt;
	vec3 worn = mix(grimy, papered, paper);

	// Along a wall: its horizontal run and its height. On floors and tops, just the plan.
	float upright = 1.0 - abs(world_normal.y);
	float run = world_pos.x * abs(world_normal.z) + world_pos.z * abs(world_normal.x);
	vec2 wall_uv = mix(world_pos.xz, vec2(run, world_pos.y), upright);

	float blot = fbm(wall_uv * 0.7);
	worn *= mix(1.0, 0.62, smoothstep(0.4, 0.75, blot));

	// Damp rising from the floor, ragged at the top, with a darker tide line.
	float h = mod(world_pos.y + 0.02, storey);
	float edge = 0.38 + 0.5 * fbm(vec2(run * 1.3, 0.0));
	float damp = (1.0 - smoothstep(edge - 0.12, edge, h)) * upright;
	float tide = smoothstep(edge - 0.1, edge - 0.02, h) * (1.0 - smoothstep(edge - 0.02, edge + 0.02, h)) * upright;
	worn = mix(worn, worn * vec3(0.6, 0.55, 0.44), damp);
	worn *= 1.0 - 0.35 * tide;

	// Streaks from the ceiling: thin vertical runs that fade on the way down.
	float streak = smoothstep(0.52, 0.9, value_noise(vec2(run * 11.0, world_pos.y * 0.35)));
	streak *= smoothstep(storey * 0.35, storey * 0.9, h) * upright;
	worn *= 1.0 - 0.35 * streak;

	// Paint flaking off the wood underneath: the peel texture's bare wood (warm) shows where it is.
	vec3 flake = triplanar(peel_tex, p * 1.6, local_normal);
	float bare = smoothstep(0.07, 0.16, flake.r - flake.b) * peel;
	worn = mix(worn, flake * vec3(1.1, 1.0, 0.92), bare);

	ALBEDO = mix(paint, worn, wear);
	ROUGHNESS = mix(roughness_value, 0.96, wear);
}
