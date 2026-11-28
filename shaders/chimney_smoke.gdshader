shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never, shadows_disabled;

uniform sampler2D smoke_noise : filter_linear_mipmap, repeat_enable;
uniform vec3 shaded_smoke : source_color = vec3(0.43, 0.44, 0.45);
uniform vec3 lit_smoke : source_color = vec3(0.8, 0.8, 0.78);

varying flat float puff_seed;

void vertex() {
	puff_seed = fract(sin(float(INSTANCE_ID) * 78.233 + 1.0) * 43758.5453);
	VERTEX.xy *= vec2(length(MODEL_MATRIX[0].xyz), length(MODEL_MATRIX[1].xyz));
	mat4 camera_facing = mat4(INV_VIEW_MATRIX[0], INV_VIEW_MATRIX[1], INV_VIEW_MATRIX[2], MODEL_MATRIX[3]);
	MODELVIEW_MATRIX = VIEW_MATRIX * camera_facing;
}

void fragment() {
	vec2 center = UV - vec2(0.5);
	vec2 sample_uv = UV * 0.8 + vec2(puff_seed, puff_seed * 0.7);
	float body = texture(smoke_noise, sample_uv + TIME * vec2(0.018, -0.024)).r;
	float wisps = texture(smoke_noise, sample_uv * 1.8 - TIME * vec2(0.026, 0.016)).r;
	float radius = length(center) + (body - 0.5) * 0.17;
	float feather = 1.0 - smoothstep(0.12, 0.47, radius);
	float density = smoothstep(0.17, 0.72, body * 0.76 + wisps * 0.24);
	float light = clamp(0.74 - center.y * 0.56 - density * 0.27, 0.0, 1.0);
	ALBEDO = mix(shaded_smoke, lit_smoke, light);
	ALPHA = COLOR.a * feather * density;
}
