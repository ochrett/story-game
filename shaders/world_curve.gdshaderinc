// Shared "rolling log" horizon curve for every world material.
// Declared as a project-wide global uniform so it can be tuned in one place.
global uniform float curve_strength;
global uniform vec3 curve_camera_position;

vec3 curve_world_position(vec3 world_pos) {
	vec2 d = world_pos.xz - curve_camera_position.xz;
	world_pos.y -= dot(d, d) * curve_strength;
	return world_pos;
}
