shader_type spatial;
render_mode unshaded, cull_back, depth_draw_opaque, fog_disabled;

#include "res://shaders/world_curve.gdshaderinc"

uniform sampler2D albedo_tex : source_color, filter_linear_mipmap;
uniform vec4 tint : source_color = vec4(1.0, 1.0, 1.0, 1.0);
uniform bool use_curve = false;

void vertex() {
	if (use_curve) {
		vec4 world = MODEL_MATRIX * vec4(VERTEX, 1.0);
		world.xyz = curve_world_position(world.xyz);
		VERTEX = (inverse(MODEL_MATRIX) * world).xyz;
	}
}

void fragment() {
	ALBEDO = texture(albedo_tex, UV).rgb * tint.rgb;
}
