shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_opaque, shadows_disabled;

// Faces are flat sprites while the plush body meshes bend with the diorama
// curve. Without the same bend the face stays where the head used to be and
// drifts up off the skull as the camera moves away, so mirror the body
// vertex displacement here.
#include "res://shaders/world_curve.gdshaderinc"

uniform sampler2D albedo_tex : source_color, filter_linear_mipmap_anisotropic;

void vertex() {
	vec4 world = MODEL_MATRIX * vec4(VERTEX, 1.0);
	world.xyz = curve_world_position(world.xyz);
	VERTEX = (inverse(MODEL_MATRIX) * world).xyz;
}

void fragment() {
	vec4 c = texture(albedo_tex, UV);
	ALBEDO = c.rgb;
	ALPHA = c.a;
	ALPHA_SCISSOR_THRESHOLD = 0.5;
}
