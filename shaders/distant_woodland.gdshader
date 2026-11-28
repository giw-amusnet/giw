shader_type spatial;
render_mode cull_disabled, diffuse_lambert_wrap, specular_disabled;

uniform sampler2D trees : source_color, filter_linear_mipmap, repeat_disable;
varying flat vec3 leaf_tint;

void vertex() {
	// Each MultiMesh instance draws one of four stands, optionally mirrored.
	uint seed = uint(INSTANCE_ID) * 747796405u + 2891336453u;
	seed = ((seed >> ((seed >> 28u) + 4u)) ^ seed) * 277803737u;
	seed = (seed >> 22u) ^ seed;
	if ((seed & 4u) != 0u) {
		UV.x = 1.0 - UV.x;
	}
	uint tile = uint(INSTANCE_ID) & 3u;
	UV = (UV + vec2(float(tile & 1u), float(tile >> 1u))) * 0.5;
	float warmth = float((seed >> 3u) & 255u) / 255.0;
	leaf_tint = mix(vec3(0.92, 0.96, 1.03), vec3(1.07, 1.02, 0.90), warmth);

	// Rotate about world up and retain the width and height of each stand.
	vec3 right = normalize(vec3(INV_VIEW_MATRIX[0].x, 0.0, INV_VIEW_MATRIX[0].z));
	vec3 up = vec3(0.0, 1.0, 0.0);
	mat4 upright = mat4(vec4(right, 0.0), vec4(up, 0.0), vec4(cross(right, up), 0.0), MODEL_MATRIX[3]);
	VERTEX.xy *= vec2(length(MODEL_MATRIX[0].xyz), length(MODEL_MATRIX[1].xyz));
	MODELVIEW_MATRIX = VIEW_MATRIX * upright;
	MODELVIEW_NORMAL_MATRIX = mat3(MODELVIEW_MATRIX);
	NORMAL = vec3(0.0, 0.6, 0.8);
}

void fragment() {
	vec4 foliage = texture(trees, UV);
	ALBEDO = foliage.rgb * leaf_tint;
	ALPHA = foliage.a;
	ALPHA_SCISSOR_THRESHOLD = 0.43;
	ROUGHNESS = 1.0;
}
