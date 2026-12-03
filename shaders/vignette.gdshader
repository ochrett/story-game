shader_type canvas_item;

// Subtle darkened corners; part of the project's moody look.
uniform float strength : hint_range(0.0, 1.0) = 0.38;
uniform float radius : hint_range(0.2, 1.0) = 0.55;

void fragment() {
	vec2 uv = UV - 0.5;
	uv.x *= 1.15;
	float d = length(uv);
	float v = smoothstep(radius, 0.95, d);
	COLOR = vec4(0.0, 0.0, 0.0, v * strength);
}
