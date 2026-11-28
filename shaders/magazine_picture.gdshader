shader_type canvas_item;
// The photos in the gardening magazine (scripts/magazine.gd), painted in code: 0 a garden path between borders,
// 1 a potting bench with pots, 2 cosmos in flower (pink, white and deep rose). A little grain, like print.

uniform int kind = 2;

float hash(vec2 p) {
	vec3 p3 = fract(vec3(p.xyx) * 0.1031);
	p3 += dot(p3, p3.yzx + 33.33);
	return fract((p3.x + p3.y) * p3.z);
}

float noise(vec2 p) {
	vec2 i = floor(p);
	vec2 f = fract(p);
	f = f * f * (3.0 - 2.0 * f);
	return mix(mix(hash(i), hash(i + vec2(1, 0)), f.x), mix(hash(i + vec2(0, 1)), hash(i + vec2(1, 1)), f.x), f.y);
}

float fbm(vec2 p) {
	return noise(p) * 0.5 + noise(p * 2.1) * 0.3 + noise(p * 4.3) * 0.2;
}

// one cosmos head at c, radius r: eight notched petals round a yellow heart. Returns (petal, heart) coverage.
vec2 cosmos(vec2 uv, vec2 c, float r, float turn) {
	vec2 d = uv - c;
	float a = atan(d.y, d.x) + turn;
	float l = length(d) / r;
	float petal = 0.62 + 0.38 * pow(abs(cos(a * 4.0)), 0.5) - 0.07 * pow(abs(cos(a * 12.0)), 6.0);
	return vec2(smoothstep(petal, petal - 0.06, l) * smoothstep(0.18, 0.24, l), smoothstep(0.26, 0.22, l));
}

void fragment() {
	vec2 uv = UV;
	vec3 col;
	float g = fbm(uv * 9.0);
	if (kind == 0) {
		// a gravel path running away between green borders full of flowers
		vec3 green = mix(vec3(0.18, 0.32, 0.14), vec3(0.36, 0.52, 0.22), g);
		float half_w = mix(0.05, 0.32, uv.y);
		float path = step(abs(uv.x - 0.5 - (1.0 - uv.y) * 0.08), half_w);
		vec3 gravel = mix(vec3(0.62, 0.58, 0.5), vec3(0.8, 0.76, 0.66), fbm(uv * 60.0));
		col = mix(green, gravel, path);
		float dots = step(0.72, fbm(uv * 26.0)) * (1.0 - path) * step(0.35, uv.y);
		col = mix(col, mix(vec3(0.85, 0.4, 0.5), vec3(0.92, 0.85, 0.4), hash(floor(uv * 26.0))), dots * 0.8);
		col = mix(col, vec3(0.7, 0.8, 0.88), smoothstep(0.32, 0.22, uv.y));  // sky
	} else if (kind == 1) {
		// a wooden bench against a wall, terracotta pots on it
		col = mix(vec3(0.6, 0.55, 0.46), vec3(0.72, 0.66, 0.56), g);  // wall
		float top = step(0.55, uv.y) * step(uv.y, 0.6);
		float legs = step(0.6, uv.y) * (step(abs(uv.x - 0.18), 0.02) + step(abs(uv.x - 0.82), 0.02));
		vec3 wood = mix(vec3(0.38, 0.26, 0.16), vec3(0.5, 0.36, 0.22), fbm(vec2(uv.x * 3.0, uv.y * 40.0)));
		col = mix(col, wood, clamp(top + legs, 0.0, 1.0));
		for (int i = 0; i < 4; i++) {
			float x = 0.24 + float(i) * 0.17;
			float w = mix(0.045, 0.06, (0.55 - uv.y) / 0.12);
			float pot = step(abs(uv.x - x), w) * step(0.43, uv.y) * step(uv.y, 0.55);
			col = mix(col, vec3(0.66, 0.34, 0.2) * (0.85 + 0.3 * g), pot);
		}
		col = mix(col, vec3(0.3, 0.26, 0.22), step(0.6, uv.y) * (1.0 - legs) * 0.4);  // shade under it
	} else {
		// cosmos in flower against soft feathery green
		col = mix(vec3(0.16, 0.3, 0.12), vec3(0.42, 0.6, 0.26), fbm(uv * 14.0));
		vec3 colours[3] = { vec3(0.93, 0.5, 0.7), vec3(0.97, 0.95, 0.94), vec3(0.72, 0.14, 0.34) };
		for (int i = 0; i < 14; i++) {
			vec2 c = vec2(hash(vec2(float(i) * 3.7 + 0.5, 11.3)), hash(vec2(17.1, float(i) * 5.3 + 0.2)));
			c = c * 0.9 + 0.05;
			float r = mix(0.06, 0.12, hash(vec2(float(i) * 9.1, 3.1)));
			vec2 f = cosmos(uv * vec2(1.0, 1.25), c * vec2(1.0, 1.25), r, float(i));
			vec3 petal = colours[i % 3] * (0.85 + 0.25 * noise(uv * 80.0));
			col = mix(col, petal, f.x);
			col = mix(col, vec3(0.95, 0.72, 0.12), f.y);
		}
	}
	col *= 0.92 + 0.12 * hash(uv * 811.0);  // print grain
	COLOR = vec4(col, 1.0);
}
