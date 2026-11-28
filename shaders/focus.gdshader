shader_type canvas_item;
// Focusing on a memory: the edges blur and darken, and the picture fades to sepia.
// `amount` goes 0..1 with the hold progress.

uniform float amount : hint_range(0.0, 1.0) = 0.0;
uniform sampler2D screen : hint_screen_texture, filter_linear_mipmap;

void fragment() {
	float edge = smoothstep(0.12, 0.7, distance(SCREEN_UV, vec2(0.5))) * amount;
	vec3 c = textureLod(screen, SCREEN_UV, edge * 3.5).rgb;
	float l = dot(c, vec3(0.299, 0.587, 0.114));
	vec3 sepia = vec3(l * 1.08, l * 0.86, l * 0.62);
	c = mix(c, sepia, amount * 0.9);
	c *= 1.0 - edge * 0.85;
	COLOR = vec4(c, 1.0);
}
