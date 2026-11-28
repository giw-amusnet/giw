shader_type spatial;
render_mode unshaded, cull_disabled;
// What Orin sees from his kitchen window: a grey, rainy morning in Brinport. The block of flats across the
// street (a few lit windows), roofs and haze behind it, and rain falling in front. Painted on one big quad.

uniform vec3 sky_top : source_color = vec3(0.56, 0.59, 0.63);
uniform vec3 sky_low : source_color = vec3(0.66, 0.68, 0.7);
uniform vec3 facade : source_color = vec3(0.34, 0.33, 0.32);
uniform vec3 lit : source_color = vec3(0.95, 0.72, 0.42);
uniform float haze = 0.35;

float hash(vec2 p) { return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453); }

float rain(vec2 uv, float cols, float speed, float len, float seed) {
	float c = floor(uv.x * cols);
	float on = step(0.55, hash(vec2(c, seed)));
	float y = fract(uv.y * 2.0 - TIME * speed * (0.8 + 0.4 * hash(vec2(c, seed + 1.0))) + hash(vec2(c, seed + 2.0)));   // uv.y grows downwards, so this falls
	float x = abs(fract(uv.x * cols) - 0.5);
	return on * (1.0 - smoothstep(0.0, len, y)) * smoothstep(len * 0.1, 0.0, y - len) * (1.0 - smoothstep(0.05, 0.2, x));
}

void fragment() {
	vec2 uv = UV;                     // (0,0) top left
	vec3 c = mix(sky_top, sky_low, uv.y);
	// far roofs in the haze
	float far = 0.2 + 0.05 * step(0.5, hash(vec2(floor(uv.x * 9.0), 1.0))) + 0.03 * step(0.7, hash(vec2(floor(uv.x * 23.0), 4.0)));
	c = mix(c, mix(facade, sky_low, 0.75), step(far, uv.y));
	// the block across the street
	float top = 0.27;
	if (uv.y > top) {
		vec2 g = vec2((uv.x - 0.03) * 64.0, (uv.y - top - 0.015) * 20.0);
		vec2 cell = floor(g), f = fract(g);
		float win = step(0.22, f.x) * step(f.x, 0.78) * step(0.2, f.y) * step(f.y, 0.72);
		vec3 wc = mix(vec3(0.2, 0.22, 0.24), vec3(0.42, 0.45, 0.48), f.y);          // dark glass, sky in it
		if (hash(cell + 11.0) > 0.86) wc = lit * (0.55 + 0.3 * hash(cell));         // someone's light is on
		vec3 wall = facade * (0.92 + 0.08 * hash(vec2(cell.x, 3.0)));
		wall *= 1.0 - 0.15 * step(0.9, f.y);                                        // ledge shadow
		c = mix(wall, wc, win);
		c = mix(c, sky_low, haze * 0.6);
	}
	c = mix(c, sky_low, haze * 0.25);
	// rain, near and far
	float r = rain(uv, 140.0, 1.3, 0.08, 1.0) * 0.12 + rain(uv + 0.3, 260.0, 1.0, 0.05, 5.0) * 0.07;
	c += vec3(r);
	ALBEDO = c;
}
