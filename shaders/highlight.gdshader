shader_type spatial;
render_mode unshaded, blend_add, depth_draw_never, cull_back;
// Drawn over something the player can take (as its material_overlay): a warm glow, brightest at the
// edges, that breathes slowly. `strength` goes up when it's the one in reach.

uniform vec3 tint : source_color = vec3(1.0, 0.8, 0.52);
uniform float strength = 0.5;

void fragment() {
	float rim = pow(1.0 - clamp(dot(NORMAL, VIEW), 0.0, 1.0), 2.0);
	float pulse = 0.7 + 0.3 * sin(TIME * 3.0);
	ALBEDO = tint * (0.14 + rim) * strength * pulse;
}
