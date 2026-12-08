shader_type spatial;
render_mode diffuse_lambert, specular_disabled, cull_back, depth_draw_opaque;

// Untextured counterpart to world.gdshader, used by Style.flat_lit() and
// Style.metal(). Same diorama curve and half-Lambert wrap so flat-coloured
// props (signs, trims, canopies, umbrellas) bend with the rest of the town.

#include "res://shaders/world_curve.gdshaderinc"

uniform vec4 tint : source_color = vec4(1.0, 1.0, 1.0, 1.0);
uniform float metallic_value : hint_range(0.0, 1.0) = 0.0;
uniform float roughness_value : hint_range(0.0, 1.0) = 1.0;
uniform vec4 emission_color : source_color = vec4(0.0, 0.0, 0.0, 1.0);
uniform float emission_energy = 0.0;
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
	METALLIC = metallic_value;
	ROUGHNESS = roughness_value;
	SPECULAR = 0.05;
	EMISSION = emission_color.rgb * emission_energy;
}

void light() {
	float ndl = dot(NORMAL, LIGHT);
	float wrap = clamp((ndl + 0.55) / 1.55, 0.0, 1.0);
	DIFFUSE_LIGHT += wrap * ATTENUATION * LIGHT_COLOR / PI;
}
