// Adapted from SimpleGrassTextured, Copyright (c) 2023 IcterusGames (MIT).
shader_type spatial;
render_mode cull_disabled, depth_draw_opaque, world_vertex_coords;

uniform sampler2D grass_texture : source_color, filter_linear_mipmap_anisotropic, repeat_disable;
uniform sampler2D wind_pattern : filter_linear_mipmap, repeat_enable;
uniform vec4 grass_tint : source_color = vec4(0.93, 0.96, 0.88, 1.0);

varying vec3 tuft_tint;

void vertex() {
	vec3 root = MODEL_MATRIX[3].xyz;
	float tip = pow(COLOR.r, 1.7);
	vec2 wind_uv = root.xz * 0.08 - vec2(0.035, 0.018) * TIME;
	float breeze = textureLod(wind_pattern, wind_uv, 0.0).r;
	VERTEX.xz += vec2(0.82, 0.43) * tip * (0.015 + 0.065 * breeze);
	tuft_tint = mix(vec3(0.77, 0.81, 0.73), vec3(1.06, 1.02, 0.96), INSTANCE_CUSTOM.x);
}

void fragment() {
	vec4 leaf = texture(grass_texture, UV);
	float base_shade = mix(0.63, 1.0, 1.0 - UV.y);
	float leaf_luminance = dot(leaf.rgb, vec3(0.2126, 0.7152, 0.0722));
	vec3 meadow_color = mix(leaf.rgb, leaf_luminance * vec3(1.02, 1.03, 0.79), 0.37);
	ALBEDO = meadow_color * grass_tint.rgb * tuft_tint * base_shade;
	vec3 ground_up = (VIEW_MATRIX * vec4(0.0, 1.0, 0.0, 0.0)).xyz;
	NORMAL = normalize(mix(NORMAL, ground_up, 0.75));
	ROUGHNESS = 0.94;
	SPECULAR = 0.12;
	ALPHA = leaf.a;
	ALPHA_SCISSOR_THRESHOLD = 0.43;
}
