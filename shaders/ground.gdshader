shader_type spatial;

uniform vec4 base_color : source_color = vec4(0.58, 0.64, 0.7, 1.0);
uniform vec4 line_color : source_color = vec4(0.4, 0.46, 0.52, 1.0);
uniform float cell_size = 2.0;

varying vec3 world_position;

void vertex() {
	world_position = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}

void fragment() {
	vec2 coord = world_position.xz / cell_size;
	vec2 distance_to_line = abs(fract(coord - 0.5) - 0.5) / fwidth(coord);
	float line = 1.0 - min(min(distance_to_line.x, distance_to_line.y), 1.0);
	ALBEDO = mix(base_color.rgb, line_color.rgb, line);
	ROUGHNESS = 0.9;
}
