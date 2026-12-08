shader_type spatial;
render_mode unshaded, blend_mix, cull_disabled, depth_draw_never, shadows_disabled, fog_disabled;

// Rain look on the ground: wet sheen, mirror ripple rings and a faint colour
// wash. One flat overlay above the road/yard/court, so every surface owned by
// the kit gets ripples without touching a single material.

uniform float rain_amount : hint_range(0.0, 1.0) = 0.0;
uniform vec4 wet_tint : source_color = vec4(0.10, 0.12, 0.15, 1.0);
uniform vec4 ripple_color : source_color = vec4(0.70, 0.78, 0.92, 1.0);
uniform vec4 sheen_color : source_color = vec4(0.62, 0.70, 0.82, 1.0);
uniform float ripple_density : hint_range(0.4, 12.0) = 2.2;
uniform float ripple_speed : hint_range(0.2, 4.0) = 1.5;
uniform float ripple_strength : hint_range(0.0, 2.0) = 0.42;
uniform float sheen_strength : hint_range(0.0, 1.0) = 0.30;
// Ripples fade out with distance; past this range the rings would only alias
// into visual noise.
uniform float ripple_range : hint_range(4.0, 80.0) = 48.0;
uniform float patchiness : hint_range(0.0, 1.0) = 0.55;
uniform float puddle_scale = 0.055;

varying vec3 world_pos;

float hash21(vec2 p) {
	p = fract(p * vec2(123.34, 456.21));
	p += dot(p, p + 45.32);
	return fract(p.x * p.y);
}

float vnoise(vec2 p) {
	vec2 i = floor(p);
	vec2 f = fract(p);
	f = f * f * (3.0 - 2.0 * f);
	float a = hash21(i);
	float b = hash21(i + vec2(1.0, 0.0));
	float c = hash21(i + vec2(0.0, 1.0));
	float d = hash21(i + vec2(1.0, 1.0));
	return mix(mix(a, b, f.x), mix(c, d, f.x), f.y);
}

// One ring: a cell spawns a drop at a hashed phase, expands and fades.
float ripple_layer(vec2 p, float t, float density, float speed) {
	vec2 q = p * density;
	vec2 cell = floor(q);
	vec2 local = fract(q) - 0.5;
	float h = hash21(cell);
	// stagger the last-row/column so the grid never lines up
	vec2 jitter = vec2(hash21(cell + 11.3), hash21(cell + 27.9)) - 0.5;
	local -= jitter * 0.6;
	float phase = fract(t * speed + h * 7.0);
	// A raindrop ring is a hand's width across, so the cell stays small and
	// each ring only ever grows to a fraction of it.
	float radius = phase * 0.40;
	float ring = smoothstep(0.070, 0.0, abs(length(local) - radius));
	float fade = (1.0 - phase) * (1.0 - phase);
	return ring * fade;
}

void vertex() {
	world_pos = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}

void fragment() {
	if (rain_amount <= 0.001) {
		discard;
	}
	vec2 p = world_pos.xz;
	// Puddles: low-frequency patches decide where the ground is really wet.
	float wet_noise = vnoise(p * puddle_scale) * 0.65 + vnoise(p * puddle_scale * 3.1) * 0.35;
	float wet = mix(1.0, smoothstep(0.28, 0.78, wet_noise), patchiness) * rain_amount;

	float t = TIME;
	float r = ripple_layer(p, t, ripple_density * 1.0, ripple_speed);
	r += ripple_layer(p + vec2(0.37, 0.71), t, ripple_density * 1.45, ripple_speed * 0.78) * 0.55;
	r += ripple_layer(p + vec2(1.13, 0.29), t, ripple_density * 2.05, ripple_speed * 1.15) * 0.30;
	// Rings close to the camera only: far away they are sub-pixel and would
	// shimmer instead of read as water.
	float near = 1.0 - smoothstep(ripple_range * 0.6, ripple_range, distance(world_pos, CAMERA_POSITION_WORLD));
	r *= near;

	// Darkening plus a soft sheen band keeps the ground readable instead of
	// turning into a black sheet under heavy rain.
	vec3 col = wet_tint.rgb;
	float alpha = wet * 0.34;
	col = mix(col, sheen_color.rgb, sheen_strength * wet);
	alpha += r * wet * ripple_strength * 0.45;
	col = mix(col, ripple_color.rgb, clamp(r * 1.15, 0.0, 1.0));

	ALBEDO = col;
	ALPHA = clamp(alpha, 0.0, 0.62);
}
