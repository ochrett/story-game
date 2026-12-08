shader_type canvas_item;
render_mode blend_add, unshaded;

// Morning sun flare: starburst core, streak rays, a few soft discs along the
// sun-to-screen-centre line and a wide veil. Every term is analytic, so there
// are no textures to ship and it stays readable at any resolution.

uniform float intensity : hint_range(0.0, 2.0) = 0.0;
uniform float ray_length : hint_range(0.0, 0.6) = 0.30;
uniform float ray_width : hint_range(0.0, 0.02) = 0.0028;
uniform float core_size : hint_range(0.005, 0.3) = 0.036;
uniform vec4 core_color : source_color = vec4(1.0, 0.98, 0.92, 1.0);
uniform vec4 ray_color : source_color = vec4(1.0, 0.92, 0.76, 1.0);
uniform vec4 halo_color : source_color = vec4(1.0, 0.86, 0.62, 1.0);
uniform vec2 sun_uv = vec2(0.5, 0.3);
uniform float aspect = 1.777;
uniform float wheel_rotation = 0.27;

float ray(vec2 uv, float ang, float len, float width) {
	// Distance from the pixel to a thin line through the sun point.
	vec2 d = vec2(cos(ang), sin(ang));
	vec2 q = uv - sun_uv;
	q.x *= aspect;
	float along = dot(q, d);
	float across = abs(dot(q, vec2(-d.y, d.x)));
	float reach = clamp(along / len, 0.0, 1.0);
	float falloff = pow(1.0 - reach, 2.2) * step(0.0, along);
	float w = width + 0.0016 * reach;
	return falloff * smoothstep(w, 0.0, across);
}

void fragment() {
	vec2 q = UV - sun_uv;
	q.x *= aspect;
	float r = length(q);

	// Starburst: a long cross, eight shorter rays on a slowly turning wheel.
	float rays = ray(UV, wheel_rotation, ray_length, ray_width) * 1.25;
	rays += ray(UV, wheel_rotation + 1.5708, ray_length * 0.72, ray_width * 0.85) * 0.9;
	for (int i = 0; i < 8; i++) {
		float a = wheel_rotation + float(i) * 0.7854 + 0.39;
		float len = ray_length * (0.30 + 0.18 * fract(float(i) * 0.37));
		rays += ray(UV, a, len, ray_width * 0.6);
	}

	// Core: a tight hot disc with a long soft bloom.
	float core = smoothstep(core_size, 0.0, r) * 1.0;
	core += smoothstep(core_size * 2.6, 0.0, r) * 0.34;
	float halo = smoothstep(core_size * 7.0, 0.0, r) * 0.10;
	float veil = smoothstep(0.62, 0.0, r) * 0.016;

	// Ghost discs along the line sun -> screen centre, the classic lens echo.
	vec3 ghosts = vec3(0.0);
	vec2 axis = vec2(0.5, 0.5) - sun_uv;
	for (int i = 1; i <= 4; i++) {
		vec2 gp = sun_uv + axis * (float(i) * 0.42);
		vec2 gq = UV - gp;
		gq.x *= aspect;
		float gs = 0.018 + 0.024 * fract(float(i) * 0.61);
		float disc = smoothstep(gs, gs * 0.55, length(gq)) * 0.07;
		vec3 tint = vec3(0.85, 0.62, 1.0);
		if (i == 2) { tint = vec3(0.55, 0.86, 1.0); }
		else if (i == 3) { tint = vec3(1.0, 0.74, 0.55); }
		else if (i == 4) { tint = vec3(0.75, 1.0, 0.82); }
		ghosts += tint * disc;
	}

	vec3 col = core_color.rgb * core;
	col += ray_color.rgb * rays * 1.15;
	col += halo_color.rgb * halo;
	col += halo_color.rgb * veil;
	col += ghosts;
	float lum = clamp(dot(col, vec3(0.333)), 0.0, 1.0) * intensity;
	COLOR = vec4(col * intensity, lum);
}