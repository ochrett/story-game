shader_type sky;

// Story-driven sky. Named atmosphere moments (see scripts/atmosphere.gd) blend
// every colour and light value here, so a chapter can move the village from
// morning gold through afternoon blue into a burnt-orange sunset without any
// gameplay clock. The sun/moon discs are painted from the light direction, not
// from a fixed location, so they always land in the same part of the camera's
// view and rise/set on the same side of the road.

uniform vec4 zenith_color : source_color = vec4(0.30, 0.60, 0.92, 1.0);
uniform vec4 horizon_color : source_color = vec4(0.78, 0.90, 0.97, 1.0);
uniform vec4 lower_horizon_color : source_color = vec4(0.86, 0.93, 0.96, 1.0);
uniform vec4 ground_color : source_color = vec4(0.42, 0.62, 0.74, 1.0);
uniform float horizon_softness : hint_range(0.05, 1.0) = 0.28;

uniform vec4 sun_color : source_color = vec4(1.0, 0.96, 0.86, 1.0);
uniform vec4 sun_glow_color : source_color = vec4(1.0, 0.82, 0.58, 1.0);
uniform float sun_size : hint_range(0.0, 8.0) = 1.7;
uniform float sun_glow_radius : hint_range(0.0, 90.0) = 6.0;
uniform float sun_glow_strength : hint_range(0.0, 4.0) = 0.62;
uniform float sun_visible : hint_range(0.0, 1.0) = 1.0;

uniform vec4 moon_color : source_color = vec4(0.88, 0.92, 1.0, 1.0);
uniform vec4 moon_glow_color : source_color = vec4(0.62, 0.72, 1.0, 1.0);
uniform float moon_size : hint_range(0.0, 9.0) = 2.6;
uniform float moon_glow_radius : hint_range(0.0, 90.0) = 20.0;
uniform float moon_glow_strength : hint_range(0.0, 4.0) = 0.65;
uniform float moon_visible : hint_range(0.0, 1.0) = 0.0;

uniform float hill_height : hint_range(0.0, 0.3) = 0.046;
uniform float hill_amplitude : hint_range(0.0, 0.2) = 0.058;
uniform float hill_strength : hint_range(0.0, 1.0) = 0.85;
uniform float star_visibility : hint_range(0.0, 1.0) = 0.0;
uniform float milky_way : hint_range(0.0, 1.0) = 0.25;
uniform float cloud_cover : hint_range(0.0, 1.0) = 0.35;
uniform vec4 cloud_light : source_color = vec4(1.0, 1.0, 1.0, 1.0);
uniform vec4 cloud_dark : source_color = vec4(0.62, 0.68, 0.78, 1.0);
uniform float cloud_softness : hint_range(0.0, 1.0) = 0.45;
uniform vec2 cloud_wind = vec2(0.004, 0.0015);
uniform float cloud_scale = 1.6;

uniform float flash : hint_range(0.0, 4.0) = 0.0;
uniform vec4 flash_color : source_color = vec4(0.78, 0.62, 1.0, 1.0);

float hash12(vec2 p) {
	vec3 p3 = fract(vec3(p.xyx) * 0.1031);
	p3 += dot(p3, p3.yzx + 33.33);
	return fract((p3.x + p3.y) * p3.z);
}

float hash13(vec3 p) {
	p = fract(p * 0.1031);
	p += dot(p, p.yzx + 33.33);
	return fract((p.x + p.y) * p.z);
}

float vnoise(vec2 p) {
	vec2 i = floor(p);
	vec2 f = fract(p);
	f = f * f * (3.0 - 2.0 * f);
	float a = hash12(i);
	float b = hash12(i + vec2(1.0, 0.0));
	float c = hash12(i + vec2(0.0, 1.0));
	float d = hash12(i + vec2(1.0, 1.0));
	return mix(mix(a, b, f.x), mix(c, d, f.x), f.y);
}

float fbm(vec2 p) {
	float v = 0.0;
	float a = 0.5;
	for (int i = 0; i < 5; i++) {
		v += vnoise(p) * a;
		p = p * 2.03 + vec2(17.1, 9.7);
		a *= 0.5;
	}
	return v;
}

void sky() {
	vec3 dir = normalize(EYEDIR);
	float h = dir.y;
	float up = clamp(h, 0.0, 1.0);
	float down = clamp(-h, 0.0, 1.0);

	// Dome: rich zenith at the top, warm band on the horizon, a solid ground
	// colour underneath so the island reads as floating over haze.
	vec3 col = mix(horizon_color.rgb, zenith_color.rgb, pow(up, horizon_softness));
	col = mix(col, lower_horizon_color.rgb, smoothstep(0.16, 0.0, up));
	if (h < 0.0) {
		col = mix(lower_horizon_color.rgb, ground_color.rgb, smoothstep(0.0, 0.55, down));
	}

	// Distant hills: a wavy silhouette pinned to the horizon in the sky itself,
	// so it sits behind the village from every camera angle and takes the
	// moment's own horizon colour instead of needing a lit mesh out there.
	if (h > -0.01) {
		float az = atan(dir.z, dir.x);
		float ridge = hill_height + hill_amplitude * (0.55 * sin(az * 3.1 + 1.3)
			+ 0.30 * sin(az * 7.7 + 0.4) + 0.15 * sin(az * 13.3 + 2.2));
		ridge = max(ridge, 0.008);
		float band = 1.0 - smoothstep(ridge - 0.004, ridge, h);
		float t = clamp(h / ridge, 0.0, 1.0);
		// Multiplied in linear light, so the factors stay low to read as a real
		// silhouette instead of a slightly dimmer copy of the haze.
		vec3 hill = lower_horizon_color.rgb * mix(0.26, 0.40, t);
		hill = mix(hill, lower_horizon_color.rgb * 0.55, smoothstep(0.4, 0.0, t) * 0.40);
		col = mix(col, hill, band * hill_strength);
	}

	// Stars: a cheap hashed field that only shows once the sky is dark.
	if (star_visibility > 0.001 && h > 0.0) {
		vec2 sp = vec2(atan(dir.z, dir.x), asin(clamp(h, -1.0, 1.0))) * vec2(150.0, 150.0);
		vec2 cell = floor(sp);
		float rnd = hash12(cell);
		vec2 centre = fract(sp) - vec2(0.5) - (vec2(hash12(cell + 3.1), hash12(cell + 7.7)) - 0.5) * 0.5;
		float dot_size = smoothstep(0.20, 0.0, length(centre));
		float star = step(0.955, rnd) * dot_size;
		float twinkle = 0.65 + 0.35 * sin(TIME * (1.3 + rnd * 2.7) + rnd * 31.0);
		vec3 twinkle_col = mix(vec3(0.85, 0.90, 1.0), vec3(1.0, 0.93, 0.82), rnd);
		col += twinkle_col * star * twinkle * star_visibility * smoothstep(0.0, 0.16, up) * 1.5;
		// A faint galactic band so the night sky is not a flat black dome.
		float band = smoothstep(0.75, 0.0, abs(dir.y - 0.35 + dir.x * 0.25));
		float milk = fbm(dir.xz * 2.4 + vec2(3.0, 1.0));
		col += vec3(0.42, 0.46, 0.62) * band * milk * star_visibility * milky_way * smoothstep(0.0, 0.2, up) * 0.22;
	}

	// Sun disc and the warm bloom around it. The glow is what makes a low sun
	// read as golden hour instead of a white dot.
	if (sun_visible > 0.001) {
		float sd = clamp(dot(dir, LIGHT0_DIRECTION), 0.0, 1.0);
		float disc = smoothstep(cos(radians(sun_size)), cos(radians(sun_size * 0.55)), sd);
		// Glow radius is expressed in degrees; converting it to an exponent
		// keeps the halo tight around the disc instead of flooding the dome.
		float glow = pow(sd, 1100.0 / max(sun_glow_radius, 1.0));
		float wide = pow(sd, 48.0) * 0.10;
		float horizon_boost = 1.0 + smoothstep(0.55, 0.0, abs(h - 0.02)) * 0.45;
		col += sun_glow_color.rgb * glow * sun_glow_strength * horizon_boost * sun_visible;
		col += sun_glow_color.rgb * wide * sun_glow_strength * sun_visible;
		col = mix(col, sun_color.rgb * 1.06, disc * sun_visible);
	}

	// Moon: a slightly irregular disc with a soft halo.
	if (moon_visible > 0.001) {
		float md = clamp(dot(dir, LIGHT1_DIRECTION), 0.0, 1.0);
		float disc = smoothstep(cos(radians(moon_size)), cos(radians(moon_size * 0.88)), md);
		float crater = 0.82 + 0.18 * fbm(dir.xy * 260.0 + dir.zx * 90.0);
		float glow = pow(md, 1500.0 / max(moon_glow_radius, 1.0));
		col += moon_glow_color.rgb * glow * moon_glow_strength * moon_visible;
		col = mix(col, moon_color.rgb * crater, disc * moon_visible);
	}

	// Clouds ride a drifting noise field. They thin towards the zenith and
	// catch the sun colour on their sunward side.
	if (cloud_cover > 0.01 && h > -0.02) {
		vec2 uv = dir.xz / max(h + 0.18, 0.08) * cloud_scale + TIME * cloud_wind;
		float n = fbm(uv * 1.6 + fbm(uv * 0.7) * 0.8);
		float cover = smoothstep(1.0 - cloud_cover * 0.78, 1.0 - cloud_cover * 0.78 + 0.30, n);
		cover *= smoothstep(-0.02, 0.16, h);
		vec3 lit = mix(cloud_dark.rgb, cloud_light.rgb, 0.35 + 0.65 * smoothstep(0.2, 0.9, n));
		if (sun_visible > 0.001) {
			float sd = clamp(dot(dir, LIGHT0_DIRECTION), 0.0, 1.0);
			lit = mix(lit, sun_glow_color.rgb * 1.1, pow(sd, 5.0) * 0.55 * sun_visible);
		}
		col = mix(col, lit, cover * cloud_softness * 2.0);
	}

	// Lightning: the whole dome jumps toward the flash colour, strongest near
	// the horizon so a strike reads as a storm coming over the hills.
	if (flash > 0.001) {
		// The dome is painted way above 1.0 so bloom and the brightening are
		// pushed by the tone mapper, and the underside of the clouds lights up
		// ahead of the clear sky, which is what a bolt overhead looks like.
		float band = 1.0 + smoothstep(0.6, 0.0, abs(h - 0.12)) * 0.9;
		float lift = flash * band * 0.55;
		col += flash_color.rgb * lift * 0.85;
		if (cloud_cover > 0.01 && h > -0.02) {
			vec2 uv = dir.xz / max(h + 0.18, 0.08) * cloud_scale + TIME * cloud_wind;
			float n = fbm(uv * 1.6 + fbm(uv * 0.7) * 0.8);
			float cover = smoothstep(1.0 - cloud_cover * 0.78, 1.0 - cloud_cover * 0.78 + 0.30, n);
			cover *= smoothstep(-0.02, 0.16, h);
			col += flash_color.rgb * flash * band * 0.85 * (0.35 + 0.65 * cover);
		}
	}

	COLOR = col;
}
