shader_type sky;

uniform sampler2D cloud_noise : repeat_enable, filter_linear_mipmap;
uniform vec4 sky_top : source_color = vec4(0.31, 0.44, 0.64, 1.0);
uniform vec4 sky_horizon : source_color = vec4(0.67, 0.70, 0.77, 1.0);
uniform vec4 cloud_shadow : source_color = vec4(0.48, 0.50, 0.62, 1.0);
uniform vec4 cloud_peach : source_color = vec4(1.0, 0.72, 0.60, 1.0);
uniform float overcast : hint_range(0.0, 1.0) = 0.0;
uniform float sun_glow : hint_range(0.0, 1.0) = 1.0;
uniform bool daylight = false;

// Stretch the clouds along one wind direction and let their scale recede towards the horizon.
vec2 cloud_plane(vec2 horizontal) {
	return vec2(dot(horizontal, vec2(0.86, 0.51)), dot(horizontal, vec2(-0.51, 0.86)));
}

float cloud_layer(vec2 uv) {
	float shape = texture(cloud_noise, uv).r;
	float curls = texture(cloud_noise, uv * 2.4 + vec2(0.43, 0.22)).r;
	float wisps = texture(cloud_noise, uv * 7.3 + vec2(0.16, 0.72)).r;
	return 0.60 * shape + 0.28 * curls + 0.12 * wisps;
}

void sky() {
	vec3 ray = EYEDIR;
	vec3 sun = LIGHT0_ENABLED ? normalize(LIGHT0_DIRECTION) : normalize(vec3(0.62, 0.15, -0.77));
	vec3 sunlight = LIGHT0_ENABLED ? LIGHT0_COLOR : vec3(1.0);
	float altitude = max(ray.y, 0.0);
	float near_sun = max(dot(ray, sun), 0.0);
	float disc_distance = length(ray - sun);
	float warmth = pow(near_sun, 2.6);
	float sky_height = pow(altitude, 0.58);
	vec3 clear_sky = mix(sky_horizon.rgb, sky_top.rgb, sky_height);
	vec3 horizon_glow = mix(vec3(1.34, 0.53, 0.105), vec3(0.90, 0.73, 0.49), overcast);
	if (daylight) { horizon_glow = sky_horizon.rgb; }
	clear_sky = mix(clear_sky, horizon_glow, sun_glow * warmth * exp(-3.2 * altitude) * 0.96);

	vec2 wind_scale = vec2(0.085, 0.19);
	vec2 uv = cloud_plane(ray.xz) * wind_scale / (altitude + 0.13) + vec2(0.29, 0.46);
	float shape = cloud_layer(uv);
	// The overcast layer thins towards the physical sun, letting a little warmth through the cloud bank.
	float cloud_fill = overcast * (0.095 - 0.12 * exp(-disc_distance * 3.2));
	float cover = smoothstep(0.455, 0.591, shape + cloud_fill) * smoothstep(-0.015, 0.075, ray.y);
	float sunward = cloud_layer(uv + cloud_plane(sun.xz) * vec2(0.013, 0.029));
	float lit_edge = clamp(0.45 + (shape - sunward) * 6.3, 0.0, 1.0);
	vec3 clouds = mix(cloud_shadow.rgb, cloud_peach.rgb, lit_edge * (0.39 + 0.61 * warmth));
	vec3 silver_lining = daylight ? 0.31 * sunlight : mix(vec3(0.65, 0.31, 0.055), vec3(0.20, 0.16, 0.10), overcast);
	clouds += silver_lining * sun_glow * warmth * lit_edge;
	vec3 colour = mix(clear_sky, clouds, cover);

	// Keep the warm halo broad and the brightest light close to the solar disc.
	float halo = exp(-disc_distance * mix(6.5, 4.2, overcast));
	float disc = (1.0 - smoothstep(0.0075, 0.0105, disc_distance)) * (1.0 - overcast);
	vec3 halo_colour = mix(vec3(2.2, 0.99, 0.14), vec3(0.82, 0.66, 0.44), overcast);
	vec3 disc_colour = vec3(7.0, 4.5, 1.65);
	if (daylight) {
		halo_colour = 1.12 * sunlight;
		disc_colour = 6.0 * mix(vec3(1.0), sunlight, 0.4);
	}
	colour += (halo_colour * halo + disc_colour * disc) * sun_glow * (1.0 - 0.79 * cover);
	colour = mix(colour, vec3(0.18, 0.17, 0.18), smoothstep(0.0, 0.24, -ray.y));
	COLOR = colour;
}
