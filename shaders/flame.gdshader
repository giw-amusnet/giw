shader_type spatial;
render_mode unshaded, blend_add, cull_disabled, depth_draw_never, shadows_disabled;
// A flickering flame on a quad (fire in the hearth, candles). `phase` differs per quad so they don't move together.

uniform vec4 color_core : source_color = vec4(1.0, 0.82, 0.42, 1.0);
uniform vec4 color_edge : source_color = vec4(1.0, 0.32, 0.05, 1.0);
uniform float speed = 1.6;
instance uniform float phase = 0.0;

float hash(vec2 p) {
	return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453);
}

float noise(vec2 p) {
	vec2 i = floor(p);
	vec2 f = fract(p);
	f = f * f * (3.0 - 2.0 * f);
	return mix(mix(hash(i), hash(i + vec2(1.0, 0.0)), f.x), mix(hash(i + vec2(0.0, 1.0)), hash(i + vec2(1.0, 1.0)), f.x), f.y);
}

void fragment() {
	float y = 1.0 - UV.y; // 0 at the base, 1 at the tip
	float t = TIME * speed + phase;
	float n = noise(vec2(UV.x * 3.0 + phase, y * 2.5 - t * 1.4));
	float sway = (noise(vec2(y * 3.0 - t, phase)) - 0.5) * 0.35 * y;
	float x = abs(UV.x - 0.5 + sway) * 2.0; // 0 in the middle, 1 at the edge
	float width = (1.0 - y) * (0.55 + 0.45 * n);
	float a = smoothstep(width, width * 0.3, x) * smoothstep(0.0, 0.12, y) * smoothstep(1.0, 0.6, y + (n - 0.5) * 0.5);
	ALBEDO = mix(color_edge.rgb, color_core.rgb, smoothstep(0.2, 0.9, a) * (1.0 - y * 0.6)) * 1.6;
	ALPHA = a;
}
