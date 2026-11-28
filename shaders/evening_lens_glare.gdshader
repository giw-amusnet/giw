shader_type spatial;
render_mode blend_add, cull_disabled, depth_draw_never, depth_test_disabled, fog_disabled, ambient_light_disabled, specular_disabled;

uniform sampler2D scene_depth : hint_depth_texture, repeat_disable, filter_nearest;
uniform sampler2D haze_noise : repeat_enable, filter_linear;
uniform float corner_haze_strength : hint_range(0.0, 0.05, 0.001) = 0.018;
instance uniform vec3 halo_tint = vec3(1.0, 0.61, 0.28);
instance uniform float ghost_strength : hint_range(0.0, 3.0) = 1.0;
instance uniform bool check_camera_shadow = false;
instance uniform float daylight_exposure = 0.0;
instance uniform vec3 reflector_position = vec3(0.0);
instance uniform vec3 reflector_normal = vec3(0.0, 0.0, 1.0);
varying flat vec2 sun_uv;
varying flat float visibility;
varying flat vec2 haze_drift;
varying flat vec2 ring_center;
varying flat vec2 arc_direction;
varying flat float ring_energy;

float open_sky(vec2 uv) {
	if (any(lessThan(uv, vec2(0.0))) || any(greaterThan(uv, vec2(1.0)))) {
		return 0.0;
	}
	// The Forward+ depth buffer clears to zero. Opaque walls and cutout leaves write depth.
	return step(textureLod(scene_depth, uv, 0.0).r, 0.000001);
}

void vertex() {
	POSITION = vec4(VERTEX.xy, 1.0, 1.0);
	vec3 look = -INV_VIEW_MATRIX[2].xyz;
	haze_drift = look.xy + look.z * vec2(0.35, 0.25);
	// The quad inherits the sun's basis. Its +Z axis points back to the solar disc.
	vec3 sun_direction = normalize(MODEL_MATRIX[2].xyz);
	vec3 view_sun = mat3(VIEW_MATRIX) * sun_direction;
	vec4 clip = PROJECTION_MATRIX * vec4(view_sun, 0.0);
	sun_uv = vec2(-2.0);
	visibility = 0.0;
	if (clip.w > 0.0) {
		sun_uv = clip.xy / clip.w * 0.5 + 0.5;
		vec2 edge = min(sun_uv, 1.0 - sun_uv);
		float in_frame = smoothstep(0.0, 0.045, min(edge.x, edge.y));
		if (in_frame > 0.0) {
			vec2 radius = abs(vec2(PROJECTION_MATRIX[0][0], PROJECTION_MATRIX[1][1])) * 0.005 / clip.w;
			float sky = open_sky(sun_uv);
			for (int i = 0; i < 12; i++) {
				float angle = float(i) * 2.3999632;
				vec2 offset = vec2(cos(angle), sin(angle)) * sqrt((float(i) + 0.5) / 12.0);
				sky += open_sky(sun_uv + radius * offset);
			}
			visibility = in_frame * sky / 13.0;
		}
	}
	ring_energy = 0.0;
	ring_center = vec2(0.0);
	arc_direction = vec2(0.0, 1.0);
	if (daylight_exposure > 0.0) {
		// Diffuse daylight grazes the lens even when the solar disc is beyond the frame.
		vec2 bearing = vec2(view_sun.x, -view_sun.y);
		float facing = smoothstep(-0.8, 0.92, -view_sun.z);
		ring_center = vec2(bearing.x * 0.48, mix(-0.42, bearing.y * 0.39, facing));
		arc_direction = normalize(vec2(-0.84 * bearing.x, 0.72 - 0.16 * bearing.y));
		ring_energy = 0.002 + 0.004 * facing + 0.115 * visibility;

		vec3 patch = (MODEL_MATRIX * vec4(reflector_position, 1.0)).xyz;
		vec4 pane_clip = PROJECTION_MATRIX * VIEW_MATRIX * vec4(patch, 1.0);
		if (pane_clip.w > 0.0) {
			vec3 ndc = pane_clip.xyz / pane_clip.w;
			vec2 pane_uv = ndc.xy * 0.5 + 0.5;
			vec2 edge = min(pane_uv, 1.0 - pane_uv);
			float in_view = smoothstep(0.0, 0.12, min(edge.x, edge.y));
			vec3 reflected = reflect(-sun_direction, normalize(mat3(MODEL_MATRIX) * reflector_normal));
			float alignment = dot(normalize(CAMERA_POSITION_WORLD - patch), reflected);
			float gain = in_view * smoothstep(0.88, 0.995, alignment);
			if (gain > 0.0) {
				// Reverse Z: a closer wall or branch hides the reflection. Average over the glass.
				vec2 stride = abs(vec2(PROJECTION_MATRIX[0][0], PROJECTION_MATRIX[1][1])) * 0.065 / pane_clip.w;
				float clear = 0.0;
				for (int i = 0; i < 4; i++) {
					vec2 tap = vec2(float(i % 2) - 0.5, float(i / 2) - 0.5) * stride;
					float depth = textureLod(scene_depth, pane_uv + tap, 0.0).r;
					clear += 1.0 - smoothstep(ndc.z * 1.01, ndc.z * 1.04, depth);
				}
				float catchlight = gain * clear * 0.25;
				vec2 pane_center = (pane_uv - 0.5) * vec2(VIEWPORT_SIZE.x / VIEWPORT_SIZE.y, 1.0);
				ring_center = mix(ring_center, pane_center * 0.60, catchlight);
				ring_energy += 0.072 * catchlight;
			}
		}
		ring_energy *= daylight_exposure;
	}
}

float aperture(vec2 p, float radius) {
	// Six softened blades leave a faint optical reflection opposite the light source.
	vec2 q = abs(p);
	float edge = max(q.y, dot(q, vec2(0.866, 0.5)));
	return 1.0 - smoothstep(radius * 0.55, radius * 1.2, edge);
}

vec3 solar_glare(vec2 uv, vec2 aspect) {
	vec2 p = (uv - sun_uv) * aspect;
	float halo = exp(-10.5 * length(p));
	float streak = exp(-8.0 * abs(p.x) - 160.0 * abs(p.y));
	vec2 axis = vec2(0.5) - sun_uv;
	vec2 ghost = (uv - (vec2(0.5) + axis * 0.55)) * aspect;
	vec2 outer_ghost = (uv - (vec2(0.5) + axis * 1.12)) * aspect;
	float rim = exp(-85.0 * abs(length(outer_ghost) - 0.066));
	float off_center = smoothstep(0.02, 0.21, length(axis * aspect));
	return halo_tint * (0.82 * halo + 0.36 * streak)
			+ (vec3(0.10, 0.15, 0.12) * aperture(ghost, 0.045)
			+ vec3(0.055, 0.029, 0.022) * rim) * off_center * ghost_strength;
}

// Slightly separated red and gold bands give the lower arc its prism edge.
vec3 amber_ring(vec2 p) {
	float radius = length(p);
	float band = (radius - 0.285) / 0.037;
	if (abs(band) > 3.5) {
		return vec3(0.0);
	}
	float crescent = smoothstep(-0.58, 0.89, dot(p / max(radius, 0.001), arc_direction));
	vec3 warm = vec3(0.80, 0.29, 0.035) * exp(-band * band);
	warm += vec3(0.34, 0.39, 0.15) * exp(-4.2 * (band + 0.66) * (band + 0.66));
	warm += vec3(0.42, 0.038, 0.012) * exp(-4.6 * (band - 0.72) * (band - 0.72));
	return warm * mix(0.035, 1.0, crescent * crescent);
}

void fragment() {
	vec2 corner = vec2(1.0 - SCREEN_UV.x, SCREEN_UV.y) - vec2(0.035, 0.025);
	corner -= haze_drift * vec2(0.018, 0.012);
	float veil = 1.0 - smoothstep(0.08, 1.0, length(corner / vec2(0.25, 0.24)));
	if (visibility <= 0.0 && veil <= 0.0 && ring_energy <= 0.0) {
		discard;
	}
	vec3 light = vec3(0.0);
	if (veil > 0.0) {
		float wisps = texture(haze_noise, corner * vec2(1.9, 2.5) + haze_drift * 0.12).r;
		light = vec3(1.0, 0.95, 0.85) * (corner_haze_strength * veil * mix(0.25, 1.0, wisps));
	}
	vec2 aspect = vec2(VIEWPORT_SIZE.x / VIEWPORT_SIZE.y, 1.0);
	if (ring_energy > 0.0) {
		light += amber_ring((SCREEN_UV - 0.5) * aspect - ring_center) * ring_energy;
	}
	if (visibility > 0.0) {
		light += solar_glare(SCREEN_UV, aspect) * visibility * (check_camera_shadow ? 0.55 : 1.0);
	}
	ALBEDO = check_camera_shadow ? light : vec3(0.0);
	EMISSION = check_camera_shadow ? vec3(0.0) : light;
	// Sample the sun's shadow map at the lens, including roofs and alpha-cut leaves.
	LIGHT_VERTEX = vec3(0.0, 0.0, -0.08);
	ALPHA = 1.0;
}

void light() {
	if (check_camera_shadow && LIGHT_IS_DIRECTIONAL) {
		DIFFUSE_LIGHT += vec3(smoothstep(0.15, 0.95, ATTENUATION));
	}
}
