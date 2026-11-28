shader_type canvas_item;
// Old paper over a flat panel: fibre grain, a few faint stains and darker, yellowed edges.

uniform vec4 tint : source_color = vec4(0.94, 0.92, 0.86, 1.0);
uniform float age = 0.25;  // 0 = new, 1 = very old and yellow
uniform float seed = 1.0;

float hash(vec2 p) { return fract(sin(dot(p, vec2(127.1, 311.7)) + seed * 17.0) * 43758.5453); }
float noise(vec2 p) {
	vec2 i = floor(p), f = fract(p);
	vec2 u = f * f * (3.0 - 2.0 * f);
	return mix(mix(hash(i), hash(i + vec2(1, 0)), u.x), mix(hash(i + vec2(0, 1)), hash(i + vec2(1, 1)), u.x), u.y);
}
float fbm(vec2 p) {
	float v = 0.0, a = 0.5;
	for (int i = 0; i < 5; i++) { v += a * noise(p); p *= 2.03; a *= 0.5; }
	return v;
}

void fragment() {
	vec2 uv = UV;
	float grain = noise(uv * vec2(900.0, 1200.0)) * 0.5 + noise(uv * vec2(160.0, 40.0)) * 0.5;
	float stain = smoothstep(0.62, 0.8, fbm(uv * 3.0 + seed));
	vec2 e = min(uv, 1.0 - uv);
	float edge = 1.0 - smoothstep(0.0, 0.09, min(e.x, e.y * 0.8)) * (0.85 + 0.15 * fbm(uv * 9.0));
	vec3 yellow = vec3(0.86, 0.76, 0.56);
	vec3 c = mix(tint.rgb, tint.rgb * yellow, age * 0.5 + edge * (0.25 + age * 0.6) + stain * age * 0.35);
	c *= 0.96 + grain * 0.06;
	COLOR = vec4(c, 1.0);
}
