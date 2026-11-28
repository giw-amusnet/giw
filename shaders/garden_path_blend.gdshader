shader_type spatial;

uniform sampler2D grass_albedo : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D grass_normal : hint_normal, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D grass_roughness : filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D path_albedo : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D path_normal : hint_normal, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D path_mask : filter_linear_mipmap, repeat_disable;
uniform vec2 mask_origin;
uniform vec2 mask_size;

uniform vec3 grass_tint : source_color = vec3(0.63, 0.72, 0.48);
uniform vec3 path_tint : source_color = vec3(0.7, 0.6, 0.48);

varying vec3 ground_position;
varying vec3 projection_weights;

void vertex() {
	ground_position = VERTEX;
	vec3 axes = abs(NORMAL);
	projection_weights = axes / (axes.x + axes.y + axes.z);
	TANGENT = normalize(vec3(axes.y + axes.z, 0.0, -axes.x));
	BINORMAL = normalize(vec3(0.0, axes.x + axes.z, -axes.y));
}

vec3 sample_grass(sampler2D map, vec3 position) {
	vec3 along_x = texture(map, vec2(-position.z, position.y)).rgb;
	vec3 along_y = texture(map, position.xz).rgb;
	vec3 along_z = texture(map, position.xy).rgb;
	return along_x * projection_weights.x + along_y * projection_weights.y + along_z * projection_weights.z;
}

void fragment() {
	vec3 grass_uv = ground_position * vec3(0.333, -0.333, 0.333);
	vec2 path_uv = ground_position.xz * 0.5;
	vec2 mask_uv = (ground_position.xz - mask_origin) / mask_size;
	float dirt = texture(path_mask, mask_uv).r;

	ALBEDO = mix(sample_grass(grass_albedo, grass_uv) * grass_tint, texture(path_albedo, path_uv).rgb * path_tint, dirt);
	NORMAL_MAP = mix(sample_grass(grass_normal, grass_uv), texture(path_normal, path_uv).rgb, dirt);
	NORMAL_MAP_DEPTH = mix(0.65, 1.0, dirt);
	ROUGHNESS = mix(sample_grass(grass_roughness, grass_uv).r, 0.95, dirt);
}
