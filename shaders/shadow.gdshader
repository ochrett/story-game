shader_type spatial;
render_mode unshaded, blend_mix, depth_draw_never, cull_disabled, shadows_disabled, fog_disabled;

#include "res://shaders/world_curve.gdshaderinc"

uniform sampler2D albedo_tex : filter_linear_mipmap;
uniform vec4 tint : source_color = vec4(1.0, 1.0, 1.0, 1.0);
uniform float use_curve = 1.0;

void vertex() {
	if (use_curve > 0.5) {
		vec4 world = MODEL_MATRIX * vec4(VERTEX, 1.0);
		world.xyz = curve_world_position(world.xyz);
		VERTEX = (inverse(MODEL_MATRIX) * world).xyz;
	}
}

void fragment() {
	vec4 tex = texture(albedo_tex, UV);
	ALBEDO = tex.rgb * tint.rgb;
	ALPHA = tex.a * tint.a;
	ALPHA_SCISSOR_THRESHOLD = 0.01;
}
