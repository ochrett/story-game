shader_type spatial;
render_mode diffuse_lambert, specular_disabled, cull_back, depth_draw_opaque;

// Shared PS1/low-poly surface shader. Use for every 3D prop so the whole
// project keeps one look: chunky flat-shaded facets, slight vertex wobble,
// and no specular highlights.
uniform vec4 albedo : source_color = vec4(0.5, 0.5, 0.5, 1.0);
uniform vec4 emission : source_color = vec4(0.0, 0.0, 0.0, 1.0);
uniform float vertex_snap : hint_range(0.0, 256.0, 1.0) = 64.0;
uniform bool flat_shading = true;

void vertex() {
	if (vertex_snap > 0.0) {
		vec4 clip = PROJECTION_MATRIX * MODELVIEW_MATRIX * vec4(VERTEX, 1.0);
		clip.xy = floor(clip.xy / clip.w * vertex_snap) / vertex_snap * clip.w;
		POSITION = clip;
	}
}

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
