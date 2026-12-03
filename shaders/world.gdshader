shader_type spatial;
render_mode diffuse_lambert, specular_disabled, cull_back, depth_draw_opaque;

#include "res://shaders/world_curve.gdshaderinc"

uniform sampler2D albedo_tex : source_color, filter_linear_mipmap, repeat_enable;
uniform vec4 tint : source_color = vec4(1.0, 1.0, 1.0, 1.0);
uniform vec2 uv_scale = vec2(1.0, 1.0);
uniform bool use_curve = true;
uniform vec4 emission_color : source_color = vec4(0.0, 0.0, 0.0, 1.0);
uniform float roughness_value : hint_range(0.0, 1.0) = 1.0;

void vertex() {
	if (use_curve) {
		vec4 world = MODEL_MATRIX * vec4(VERTEX, 1.0);
		world.xyz = curve_world_position(world.xyz);
		VERTEX = (inverse(MODEL_MATRIX) * world).xyz;
	}
	UV *= uv_scale;
}

void fragment() {
	vec4 tex = texture(albedo_tex, UV);
	ALBEDO = tex.rgb * tint.rgb * COLOR.rgb;
	EMISSION = emission_color.rgb;
	ROUGHNESS = roughness_value;
	METALLIC = 0.0;
	SPECULAR = 0.05;
}

void light() {
	// Half-Lambert wrap so shaded sides stay soft and colorful.
	float ndl = dot(NORMAL, LIGHT);
	float wrap = clamp((ndl + 0.55) / 1.55, 0.0, 1.0);
	DIFFUSE_LIGHT += wrap * ATTENUATION * LIGHT_COLOR / PI;
}
