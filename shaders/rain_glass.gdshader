shader_type spatial;
render_mode cull_disabled, depth_draw_never, specular_schlick_ggx;
// Window glass on a rainy day: faint tint, beads of water, and drops that now and then run down.

uniform vec4 tint : source_color = vec4(0.62, 0.68, 0.74, 0.1);
uniform vec2 size = vec2(1.3, 1.3);  // pane size in metres, so drops keep their size

float hash(vec2 p) { return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453); }

float beads(vec2 p, float cell) {
	vec2 g = p / cell, i = floor(g), f = fract(g) - 0.5;
	vec2 o = vec2(hash(i), hash(i + 7.3)) - 0.5;
	float r = 0.12 + 0.22 * hash(i + 3.1);
	float d = length(f - o * 0.6);
	return (1.0 - smoothstep(r * 0.6, r, d)) * step(0.35, hash(i + 1.7));
}

// p.x across the pane, p.y DOWN the pane (metres)
float runs(vec2 p) {
	float col = floor(p.x / 0.03);
	float on = step(0.86, hash(vec2(col, 2.0)));
	float speed = 0.05 + 0.12 * hash(vec2(col, 5.0));
	// 0 at the drop's head, growing up along its trail; the head slides down the glass over time
	float y = fract(TIME * speed + hash(vec2(col, 9.0)) - p.y / 1.6);
	float x = abs(fract(p.x / 0.03) - 0.5);
	float head = (1.0 - smoothstep(0.0, 0.03, y)) * (1.0 - smoothstep(0.15, 0.35, x));
	float trail = smoothstep(0.0, 0.03, y) * (1.0 - smoothstep(0.03, 0.4, y)) * (1.0 - smoothstep(0.05, 0.12, x)) * 0.5;
	return (head + trail) * on;
}

void fragment() {
	vec2 p = UV * size;   // UV.y runs down the pane
	float w = max(beads(p, 0.018), beads(p + 0.37, 0.011) * 0.7);
	w = max(w, runs(p));
	ALBEDO = mix(tint.rgb, vec3(0.85, 0.88, 0.9), w * 0.5);
	ALPHA = tint.a + w * 0.22;
	ROUGHNESS = 0.06;
	SPECULAR = 0.6 + w * 0.4;
}
