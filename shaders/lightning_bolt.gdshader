shader_type spatial;
render_mode unshaded, blend_mix, cull_disabled, depth_draw_never, shadows_disabled, fog_disabled;

// The visible half of a strike: a purple ribbon that fades toward its tips
// and edges. Geometry and jitter are generated per bolt in atmosphere.gd, so
// this only has to make it look electric. Mix blending rather than additive:
// an additive ribbon disappears into a sky that the flash has already
// brightened to near white.

uniform vec4 core_color : source_color = vec4(0.95, 0.88, 1.0, 1.0);
uniform float intensity : hint_range(0.0, 4.0) = 1.0;
uniform float edge_softness : hint_range(0.0, 1.0) = 0.55;
uniform float glow : hint_range(0.0, 4.0) = 1.0;

void fragment() {
	// UV.x runs 0..1 across the ribbon, UV.y 0 at the cloud and 1 at the ground.
	float across = abs(UV.x - 0.5) * 2.0;
	float edge = 1.0 - smoothstep(1.0 - edge_softness, 1.0, across);
	float tips = smoothstep(1.0, 0.92, UV.y) * smoothstep(0.0, 0.03, UV.y);
	// Over 1.0 so the tone mapper and the glow pass turn the core white-hot
	// while the edges stay violet.
	ALBEDO = core_color.rgb * (1.0 + glow);
	ALPHA = clamp(edge * tips * intensity, 0.0, 1.0);
}