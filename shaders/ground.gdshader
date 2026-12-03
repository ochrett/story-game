shader_type spatial;
render_mode diffuse_lambert, specular_disabled, cull_back, depth_draw_opaque;

uniform vec4 grass_color : source_color = vec4(0.34, 0.36, 0.24, 1.0);
uniform vec4 grass_alt : source_color = vec4(0.29, 0.31, 0.21, 1.0);
uniform vec4 line_color : source_color = vec4(0.24, 0.25, 0.18, 1.0);
uniform float cell_size = 3.0;
uniform float line_width = 0.05;
uniform float vertex_snap : hint_range(0.0, 256.0, 1.0) = 64.0;

varying vec3 world_position;

void vertex() {
	world_position = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	if (vertex_snap > 0.0) {
		vec4 clip = PROJECTION_MATRIX * MODELVIEW_MATRIX * vec4(VERTEX, 1.0);
		clip.xy = floor(clip.xy / clip.w * vertex_snap) / vertex_snap * clip.w;
		POSITION = clip;
	}
}

float hash21(vec2 p) {
	p = fract(p * vec2(123.34, 456.21));
	p += dot(p, p + 45.32);
	return fract(p.x * p.y);
}

float value_noise(vec2 p) {
	vec2 i = floor(p);
	vec2 f = fract(p);
	f = f * f * (3.0 - 2.0 * f);
	float a = hash21(i);
	float b = hash21(i + vec2(1.0, 0.0));
	float c = hash21(i + vec2(0.0, 1.0));
	float d = hash21(i + vec2(1.0, 1.0));
	return mix(mix(a, b, f.x), mix(c, d, f.x), f.y);
}

void fragment() {
	vec2 coord = world_position.xz / cell_size;
	vec2 local = fract(coord);

	float patch = value_noise(world_position.xz * 0.32);
	float mottle = value_noise(world_position.xz * 2.6);
	vec3 base = mix(grass_color.rgb, grass_alt.rgb, patch);
	base *= 0.88 + 0.24 * mottle;

	vec2 edge = min(local, 1.0 - local);
	float border = 1.0 - clamp(min(edge.x, edge.y) / line_width, 0.0, 1.0);

	ALBEDO = mix(base, line_color.rgb, border * 0.28);
	ROUGHNESS = 1.0;
	METALLIC = 0.0;
	SPECULAR = 0.0;
	vec3 flat_n = normalize(cross(dFdx(VERTEX), dFdy(VERTEX)));
	NORMAL = dot(flat_n, VERTEX) > 0.0 ? -flat_n : flat_n;
}
