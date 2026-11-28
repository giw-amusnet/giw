shader_type spatial;
render_mode blend_add, depth_draw_never, ambient_light_disabled;

varying vec2 pane;
varying flat vec3 pane_x;
varying flat vec3 pane_y;

void vertex() {
	pane = VERTEX.xy;
	pane_x = normalize(MODELVIEW_MATRIX[0].xyz);
	pane_y = normalize(MODELVIEW_MATRIX[1].xyz);
}

void fragment() {
	// The garden-facing glass catches the sunlight; the back and edges keep their original finish.
	if ((INV_VIEW_MATRIX * vec4(NORMAL, 0.0)).z < 0.7) {
		discard;
	}
	ALBEDO = vec3(0.0);
	ALPHA = 1.0;
}

void light() {
	if (LIGHT_IS_DIRECTIONAL) {
		// Shallow undulations in rolled glass spread the sun's reflection into streaks.
		vec2 bend = vec2(
			0.049 * sin(6.1 * pane.y + 1.3 * pane.x) + 0.014 * sin(18.0 * pane.x - 2.8 * pane.y),
			0.034 * sin(6.8 * pane.x + 2.9 * pane.y)
		);
		vec3 half_ray = normalize(LIGHT + VIEW);
		vec2 slope = vec2(dot(half_ray, pane_x), dot(half_ray, pane_y)) - bend;
		vec2 broad = slope * vec2(6.8, 2.2);
		vec2 narrow = slope * vec2(21.0, 8.0);
		float sheen = 0.48 * exp(-dot(broad, broad)) + 0.75 * exp(-dot(narrow, narrow));
		SPECULAR_LIGHT += LIGHT_COLOR * ATTENUATION * vec3(1.0, 0.60, 0.24)
				* sheen * max(dot(LIGHT, NORMAL), 0.0);
	}
}
