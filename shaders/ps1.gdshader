shader_type spatial;
render_mode diffuse_lambert, specular_disabled, cull_back, depth_draw_opaque;

uniform vec4 albedo : source_color = vec4(1.0, 1.0, 1.0, 1.0);
uniform vec4 emission : source_color = vec4(0.0, 0.0, 0.0, 1.0);
uniform bool flat_shading = true;

void fragment() {
	ALBEDO = albedo.rgb;
	EMISSION = emission.rgb;
	ROUGHNESS = 1.0;
	METALLIC = 0.0;
	SPECULAR = 0.0;

	if (flat_shading) {
		vec3 flat_n = normalize(cross(dFdx(VERTEX), dFdy(VERTEX)));
		NORMAL = dot(flat_n, VERTEX) > 0.0 ? -flat_n : flat_n;
	}
}
