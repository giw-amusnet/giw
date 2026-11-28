// Adapted from Cloud Shader by Yui Kinomoto (@arlez80), under the MIT license.
shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never, shadows_disabled, fog_disabled;

uniform vec2 wind = vec2(1.4, -0.35);
uniform float cloud_scale = 0.00125;
uniform float coverage_threshold = 0.52;
uniform vec3 cloud_light : source_color = vec3(1.0, 0.98, 0.94);
uniform vec3 cloud_shade : source_color = vec3(0.59, 0.68, 0.79);

varying vec3 world_position;

float random_value(vec2 point) {
	return fract(sin(mod(dot(point, vec2(12.9898, 78.233)), 3.14)) * 43758.5453);
}

float value_noise(vec2 point) {
	vec2 cell = floor(point);
	vec2 blend = smoothstep(vec2(0.0), vec2(1.0), fract(point));
	float bottom = mix(random_value(cell), random_value(cell + vec2(1.0, 0.0)), blend.x);
	float top = mix(random_value(cell + vec2(0.0, 1.0)), random_value(cell + vec2(1.0)), blend.x);
	return mix(bottom, top, blend.y);
}

float cloud_density(vec2 point) {
	return value_noise(point) * 0.32
		+ value_noise(point * 4.2) * 0.27
		+ value_noise(point * 8.4) * 0.19
		+ value_noise(point * 17.6) * 0.12
		+ value_noise(point * 34.3) * 0.07
		+ value_noise(point * 61.8) * 0.03;
}

void vertex() {
	world_position = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}

void fragment() {
	float elevation = normalize(world_position - CAMERA_POSITION_WORLD).y;
	float horizon_fade = smoothstep(0.055, 0.21, elevation);
	if (horizon_fade <= 0.0) {
		discard;
	}

	vec2 point = (world_position.xz - wind * TIME) * cloud_scale + vec2(4.7, -2.6);
	float density = cloud_density(point);
	float opacity = smoothstep(coverage_threshold, coverage_threshold + 0.105, density);
	if (opacity <= 0.0) {
		discard;
	}

	float sunward_density = cloud_density(point + vec2(0.012, 0.033));
	float shade = smoothstep(coverage_threshold, coverage_threshold + 0.23, sunward_density);
	ALBEDO = mix(cloud_light, cloud_shade, shade * 0.78);
	ALPHA = opacity * horizon_fade;
}
