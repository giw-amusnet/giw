shader_type spatial;
// The guide girl's first pass (scripts/ghost.gd): puts her nearest surface into the depth buffer and draws nothing,
// so her see-through colour pass after it shows only her outside, not the inside of her clothes or her far side.
render_mode unshaded, depth_draw_always, cull_back, shadows_disabled, blend_mix;

void fragment() {
	ALBEDO = vec3(0.0);
	ALPHA = 0.0;
}
