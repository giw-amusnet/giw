shader_type spatial;
// A dust sheet thrown over furniture, drawn on the plain boxes that stand in for it: dingy cotton with soft
// folds hanging down the sides (real shading, the normals bend with them), a few stains, and grey dust settled
// on top. Works in world space, so one material fits boxes of any size and turn.

uniform sampler2D cloth : source_color, filter_linear_mipmap, repeat_enable;
uniform vec3 tint : source_color = vec3(0.74, 0.71, 0.64);
uniform vec3 dust : source_color = vec3(0.5, 0.49, 0.46);
// texture repeats per metre
uniform float scale = 1.4;
// folds per metre along the sides
uniform float folds = 1.6;

varying vec3 wpos;
varying vec3 wnrm;

float hash(vec2 p) { return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453); }
float noise(vec2 p) {
	vec2 i = floor(p), f = fract(p);
	vec2 u = f * f * (3.0 - 2.0 * f);
	return mix(mix(hash(i), hash(i + vec2(1, 0)), u.x), mix(hash(i + vec2(0, 1)), hash(i + vec2(1, 1)), u.x), u.y);
}
float fbm(vec2 p) {
	float v = 0.0, a = 0.5;
	for (int i = 0; i < 4; i++) { v += a * noise(p); p *= 2.03; a *= 0.5; }
	return v;
}

void vertex() {
	wpos = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	wnrm = normalize((MODEL_MATRIX * vec4(NORMAL, 0.0)).xyz);
}

void fragment() {
	vec3 b = pow(abs(wnrm), vec3(4.0));
	b /= b.x + b.y + b.z;
	vec3 p = wpos * scale;
	vec3 tex = texture(cloth, p.zy).rgb * b.x + texture(cloth, p.xz).rgb * b.y + texture(cloth, p.xy).rgb * b.z;

	// folds: ridges running down the sides, wandering a little and fading out towards the top edge
	float side = 1.0 - b.y;
	bool faces_x = b.x > b.z;
	float along = faces_x ? wpos.z : wpos.x;
	float phase = along * folds * TAU + fbm(vec2(along * 1.7, wpos.y * 1.1)) * 5.0;
	float depth = side * (0.45 + 0.55 * noise(vec2(along * 2.3, 3.7)));
	float fold = sin(phase);
	vec3 across = faces_x ? vec3(0.0, 0.0, 1.0) : vec3(1.0, 0.0, 0.0);
	vec3 n = normalize(wnrm + across * cos(phase) * 0.55 * depth);
	// on top: a few soft creases where the sheet sags
	n = normalize(n + vec3(noise(wpos.xz * 4.0) - 0.5, 0.0, noise(wpos.zx * 4.0 + 7.0) - 0.5) * 0.25 * b.y);
	NORMAL = normalize((VIEW_MATRIX * vec4(n, 0.0)).xyz);

	vec3 col = tint * tex * mix(1.0, 0.84 + 0.16 * fold, depth);
	float stain = smoothstep(0.58, 0.82, fbm(wpos.xz * 1.6 + vec2(wpos.y * 1.3, 11.0)));
	col = mix(col, col * vec3(0.8, 0.73, 0.62), stain * 0.55);
	float settled = b.y * (0.25 + 0.35 * smoothstep(0.35, 0.75, fbm(wpos.xz * 2.5 + 3.0)));
	col = mix(col, dust, settled);
	ALBEDO = col;
	ROUGHNESS = 0.97;
}
