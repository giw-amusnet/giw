shader_type spatial;
// The family portrait (scenes/props/family_portrait.tscn): an old black-and-white print under dusty glass. Each
// person's part can get its colour back (`colour`: x Grandma, y Grandpa, z Mom and Dad, w Danny), spreading out from
// the middle of the figure, a little brighter than life. The mask (made with the photo by scripts/portrait_studio.gd)
// says who is where: red Grandma, green Grandpa, blue Mom and Dad, white Danny, blurred so the colour has a soft edge.
// `dust` greys the glass over; `wiped` clears a patch of it around `wipe_at` (Grandma's face), wider as it grows.

uniform sampler2D photo : source_color, filter_linear_mipmap;
uniform sampler2D mask : filter_linear;
// 0..1 for each part: 0 black and white, 1 in colour.
instance uniform vec4 colour = vec4(0.0);
// How much stronger than the photo the colour comes back.
uniform float vibrance = 1.35;
// 0 clean glass .. 1 years of dust.
instance uniform float dust = 0.0;
// 0 untouched .. 1 the dust wiped from around `wipe_at`.
instance uniform float wiped = 0.0;
uniform vec2 wipe_at = vec2(0.406, 0.295);
uniform vec3 dust_colour : source_color = vec3(0.62, 0.6, 0.56);

float part(float w, float on) {
	float t = 1.0 - on * 1.15;  // the colour fills in from where the mask is strongest, out to its soft edge
	return smoothstep(t, t + 0.18, w) * smoothstep(0.02, 0.2, w) * step(0.001, on);
}

float hash(vec2 p) {
	vec3 p3 = fract(vec3(p.xyx) * 0.1031);
	p3 += dot(p3, p3.yzx + 33.33);
	return fract((p3.x + p3.y) * p3.z);
}

float noise(vec2 p) {
	vec2 i = floor(p);
	vec2 f = fract(p);
	f = f * f * (3.0 - 2.0 * f);
	return mix(mix(hash(i), hash(i + vec2(1, 0)), f.x), mix(hash(i + vec2(0, 1)), hash(i + vec2(1, 1)), f.x), f.y);
}

void fragment() {
	vec3 c = texture(photo, UV).rgb;
	vec3 m = texture(mask, UV).rgb;
	float boy = min(m.r, min(m.g, m.b));
	vec4 w = vec4(m.r - boy, m.g - boy, m.b - boy, boy);
	float k = max(max(part(w.x, colour.x), part(w.y, colour.y)), max(part(w.z, colour.z), part(w.w, colour.w)));
	float l = dot(c, vec3(0.299, 0.587, 0.114));
	// an old silver print: some contrast, lifted blacks, faintly warm, darker towards the edges
	vec2 e = UV - 0.5;
	float edge = 1.0 - dot(e, e) * 0.9;
	vec3 print = mix(vec3(0.07, 0.065, 0.06), vec3(0.92, 0.89, 0.83), smoothstep(-0.05, 1.0, l)) * edge;
	vec3 vivid = clamp(mix(vec3(l), c, vibrance) * 1.1, 0.0, 1.0) * edge;
	vec3 col = mix(print, vivid, k);

	// dust on the glass: a soft uneven film, thicker towards the corners, with a few specks
	vec2 p = UV * vec2(1.333, 1.0);
	float film = noise(p * 6.0) * 0.55 + noise(p * 23.0) * 0.3 + noise(p * 70.0) * 0.15;
	float specks = step(0.985, hash(floor(p * 260.0)));
	float cover = clamp((0.5 + film * 0.45 + dot(e, e) * 0.8) * dust + specks * dust * 0.5, 0.0, 0.92);
	// the wiped patch: a ragged oval round her face, growing as it's wiped
	vec2 d = (UV - wipe_at) * vec2(1.333, 1.0);
	float r = wiped * 0.17 + (noise(UV * 30.0) - 0.5) * 0.03 * wiped;
	cover *= smoothstep(r - 0.035, r + 0.01, length(d * vec2(1.0, 0.8)));
	ALBEDO = mix(col, dust_colour, cover * 0.78);
	EMISSION = vivid * k * 0.12 * (1.0 - cover);  // fresh colour stands out from the dusty print, even in a dim room
	ROUGHNESS = mix(0.55, 0.95, cover);
}
