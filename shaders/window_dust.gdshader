shader_type spatial;
render_mode cull_disabled, depth_draw_never;
// Years of grime on a window pane. `clean` (per instance, 0..1) wipes an uneven patch from the middle out.
// `broken` (per instance, 0 = whole pane, else a seed) knocks a jagged hole through it, with cracks.
// The quad's front faces outdoors; seen from indoors the dirt glows with the daylight coming through it.

uniform vec3 grime : source_color = vec3(0.4, 0.37, 0.32);
uniform float density = 1.0;
instance uniform float clean = 0.0;
instance uniform float broken = 0.0;
instance uniform bool garden_glass = false;
instance uniform float indoor_grime_opacity : hint_range(0.0, 1.0) = 1.0;
uniform float inside_glow = 0.7;

float hash(vec2 p) { return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453); }
float noise(vec2 p) {
	vec2 i = floor(p), f = fract(p);
	vec2 u = f * f * (3.0 - 2.0 * f);
	return mix(mix(hash(i), hash(i + vec2(1, 0)), u.x), mix(hash(i + vec2(0, 1)), hash(i + vec2(1, 1)), u.x), u.y);
}
float fbm(vec2 p) {
	float v = 0.0, a = 0.5;
	for (int i = 0; i < 5; i++) { v += a * noise(p); p *= 2.07; a *= 0.5; }
	return v;
}

void fragment() {
	vec2 uv = UV;
	float n = fbm(uv * vec2(6.0, 5.0));
	float drips = fbm(vec2(uv.x * 38.0, uv.y * 2.5));          // rain has run down the dirt
	float a = density * (0.86 + 0.3 * n) * mix(1.0, 0.86, smoothstep(0.6, 0.85, drips));   // thinner where rain ran down
	a *= 0.85 + 0.25 * smoothstep(0.5, 1.0, uv.y);              // more at the bottom of the pane
	// the wiped patch: an oval from the centre with a ragged, smeared rim
	vec2 d = (uv - 0.5) * vec2(1.15, 1.0);
	float r = clean * 0.62;
	float rim = length(d) + (fbm(uv * 11.0) - 0.5) * 0.16;
	float wiped = 1.0 - smoothstep(r - 0.07, r, rim);
	a *= mix(1.0, 0.05, wiped);
	float crack = 0.0;
	if (broken > 0.0) {
		// the hole: a star of shard points round an off-centre impact, straight-ish edges between them
		vec2 c = vec2(0.5 + 0.14 * sin(broken * 3.1), 0.46 + 0.1 * cos(broken * 1.7));
		vec2 q = (uv - c) * vec2(1.2, 1.0);
		float t = (atan(q.y, q.x) + PI) / TAU * 9.0 + broken * 13.0;
		float seg = floor(t);
		float rad = mix(0.12 + 0.26 * hash(vec2(seg, broken)), 0.12 + 0.26 * hash(vec2(seg + 1.0, broken)), fract(t));
		float len = length(q);
		if (len < rad) {
			discard;
		}
		// cracks running out from the points of the hole
		float to_line = min(fract(t), 1.0 - fract(t)) / 9.0 * TAU * len;
		float reach = rad + 0.35 * hash(vec2(seg + 0.5, broken * 2.0));
		crack = (1.0 - smoothstep(0.0015, 0.004, to_line)) * (1.0 - smoothstep(reach - 0.1, reach, len));
		a = max(a, crack * 0.9);
	}
	ALBEDO = mix(grime * (0.85 + 0.3 * n), vec3(0.75, 0.75, 0.72), crack * 0.5);
	ALPHA = clamp(a, 0.0, 0.97);
	if (!FRONT_FACING) {  // indoors: a milky glow, with the shapes outside just showing through
		EMISSION = ALBEDO * inside_glow;
		ALPHA *= 0.8 * indoor_grime_opacity;
	}
	ROUGHNESS = 1.0;
	if (garden_glass && FRONT_FACING && broken == 0.0) {
		// The intact glass catches the evening sky through its remaining film of dirt.
		ALPHA *= 0.46;
		ROUGHNESS = 0.12 + 0.14 * n;
		SPECULAR = 0.9;
	}
}
