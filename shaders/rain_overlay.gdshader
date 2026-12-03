shader_type canvas_item;

// Screen-space shower used when the island turns rainy. Purely painted
// streaks so the look matches the hand-drawn reference and stays cheap.

uniform float intensity = 0.0;
uniform vec4 rain_color : source_color = vec4(0.80, 0.89, 1.0, 1.0);

float hash(vec2 p) {
	return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453);
}

float layer(vec2 uv, float scale, float speed, float density, float t) {
	vec2 p = uv * vec2(38.0, 9.0) * scale;
	p += vec2(t * speed * 0.18, t * speed * 2.4);
	vec2 id = floor(p);
	vec2 f = fract(p);
	float h = hash(id);
	float present = smoothstep(density, density + 0.12, h);
	float drift = (h - 0.5) * 0.5;
	float x = abs(f.x - 0.5 - drift);
	float streak = smoothstep(0.055, 0.0, x)
		* smoothstep(0.0, 0.18, f.y)
		* smoothstep(1.0, 0.55, f.y);
	return present * streak * (0.45 + h * 0.55);
}

void fragment() {
	vec2 uv = UV;
	uv.x += uv.y * 0.05;
	float t = TIME;
	float a = 0.0;
	a += layer(uv, 1.0, 1.0, 0.82, t) * 0.55;
	a += layer(uv + vec2(0.37, 0.11), 1.55, 0.82, 0.88, t) * 0.45;
	a += layer(uv + vec2(0.71, 0.53), 2.3, 1.3, 0.9, t) * 0.32;
	float vignette = smoothstep(0.0, 0.45, uv.y) * 0.5 + 0.5;
	COLOR = vec4(rain_color.rgb, clamp(a * intensity * 0.55 * vignette, 0.0, 0.6));
}
