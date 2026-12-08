shader_type spatial;
render_mode unshaded, blend_mix, depth_draw_never, cull_disabled, shadows_disabled, fog_disabled;

// Flat glowing marker (quest beacon, interactable rings) that still follows the
// diorama curve instead of hovering over the bent ground.

#include "res://shaders/world_curve.gdshaderinc"

uniform vec4 tint : source_color = vec4(1.0, 1.0, 1.0, 1.0);
uniform float opacity : hint_range(0.0, 1.0) = 1.0;
uniform bool use_curve = true;

void vertex() {
	if (use_curve) {
		vec4 world = MODEL_MATRIX * vec4(VERTEX, 1.0);
		world.xyz = curve_world_position(world.xyz);
		VERTEX = (inverse(MODEL_MATRIX) * world).xyz;
	}
}

void fragment() {
	ALBEDO = tint.rgb;
	ALPHA = tint.a * opacity;
}
