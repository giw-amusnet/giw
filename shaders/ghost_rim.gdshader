shader_type spatial;
// The guide girl's glow (scripts/ghost.gd): drawn over her as a second pass, brightest where her outline turns away
// from the eye, with a faint slow shimmer rising through her.
render_mode unshaded, blend_add, depth_draw_never, cull_back, shadows_disabled;

uniform vec3 rim_colour : source_color = vec3(0.62, 0.78, 1.0);
uniform float strength = 0.16;
uniform float power = 3.2;
// 0..1: Ghost fades it with her.
uniform float fade = 1.0;

void fragment() {
	float rim = pow(1.0 - clamp(dot(NORMAL, VIEW), 0.0, 1.0), power);
	float height = (INV_VIEW_MATRIX * vec4(VERTEX, 1.0)).y;
	float shimmer = 0.7 + 0.3 * sin(height * 9.0 - TIME * 1.6);
	ALBEDO = rim_colour * rim * strength * shimmer * fade;
}
