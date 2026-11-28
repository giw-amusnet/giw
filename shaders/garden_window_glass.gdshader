shader_type spatial;

uniform vec4 glass_tint : source_color = vec4(0.55, 0.65, 0.75, 0.12);
uniform float face_reflectance : hint_range(0.0, 0.25) = 0.04;

void fragment() {
	// The broad outside face of each front window looks down the garden (+Z).
	if ((INV_VIEW_MATRIX * vec4(NORMAL, 0.0)).z > 0.7) {
		float cosine = clamp(dot(normalize(NORMAL), normalize(VIEW)), 0.0, 1.0);
		float fresnel = face_reflectance + (1.0 - face_reflectance) * pow(1.0 - cosine, 5.0);
		// Blend the reflected light once for each glass/air interface of the thin pane.
		ALBEDO = vec3(0.98);
		METALLIC = 1.0;
		ROUGHNESS = 0.075;
		ALPHA = 1.0 - (1.0 - fresnel) * (1.0 - fresnel);
	} else {
		ALBEDO = glass_tint.rgb;
		ROUGHNESS = 0.15;
		ALPHA = glass_tint.a;
	}
}
