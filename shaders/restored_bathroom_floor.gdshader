shader_type spatial;

// 15 cm octagons with small coloured diamonds between their clipped corners.
uniform vec4 porcelain : source_color = vec4(0.86, 0.79, 0.66, 1.0);
uniform vec4 inset : source_color = vec4(0.31, 0.46, 0.42, 1.0);
uniform vec4 grout : source_color = vec4(0.62, 0.60, 0.53, 1.0);
varying vec2 floor_position;

void vertex() {
	floor_position = VERTEX.xz;
}

void fragment() {
	vec2 grid = floor_position / 0.15;
	vec2 edge = 0.5 - abs(fract(grid) - 0.5);
	float diagonal = (edge.x + edge.y - 0.24) * 0.707107;
	float seam = diagonal < 0.0 ? -diagonal : min(diagonal, min(edge.x, edge.y));
	float aa = max(fwidth(grid.x), fwidth(grid.y)) * 0.5;
	float glazed = smoothstep(0.010 - aa, 0.010 + aa, seam);
	vec3 ceramic = mix(inset.rgb, porcelain.rgb, smoothstep(-aa, aa, diagonal));
	ALBEDO = mix(grout.rgb, ceramic, glazed);
	ROUGHNESS = mix(0.9, 0.68, glazed);
}
