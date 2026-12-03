shader_type spatial;
render_mode unshaded, blend_mix, cull_back, depth_draw_opaque, shadows_disabled;

#include "res://shaders/world_curve.gdshaderinc"

uniform vec4 shallow_color : source_color = vec4(0.247, 0.651, 0.878, 1.0);
uniform vec4 deep_color : source_color = vec4(0.09, 0.34, 0.659, 1.0);
uniform vec4 foam_color : source_color = vec4(0.92, 0.97, 1.0, 1.0);
uniform vec4 horizon_color : source_color = vec4(0.67, 0.84, 0.95, 1.0);
uniform sampler2D caustic_tex : filter_linear_mipmap, repeat_enable;
uniform sampler2D depth_texture : hint_depth_texture, filter_linear_mipmap;
uniform float alpha : hint_range(0.0, 1.0) = 0.85;
uniform float rain_amount : hint_range(0.0, 1.0) = 0.0;

varying vec3 world_pos;

float hash21(vec2 p) {
	p = fract(p * vec2(123.34, 456.21));
	p += dot(p, p + 45.32);
	return fract(p.x * p.y);
}

void vertex() {
	vec4 world = MODEL_MATRIX * vec4(VERTEX, 1.0);
	// the ocean stays flat so it can reach the true horizon; only the land curves
	world.y += sin(world.x * 0.55 + TIME * 1.25) * 0.02;
	world.y += cos(world.z * 0.7 + TIME * 1.05) * 0.02;
	world_pos = world.xyz;
	VERTEX = (inverse(MODEL_MATRIX) * world).xyz;
}

void fragment() {
	vec3 view_dir = normalize(CAMERA_POSITION_WORLD - world_pos);
	float fresnel = pow(1.0 - clamp(view_dir.y, 0.0, 1.0), 3.0);

	// Depth difference between the water and whatever is below it.
	float raw = texture(depth_texture, SCREEN_UV).r;
	vec3 ndc = vec3(SCREEN_UV, raw) * 2.0 - 1.0;
	vec4 view = INV_PROJECTION_MATRIX * vec4(ndc, 1.0);
	view.xyz /= view.w;
	float floor_depth = -view.z;
	float water_depth = -VERTEX.z;
	float diff = max(0.0, floor_depth - water_depth);
	float shallow = smoothstep(3.2, 0.15, diff);

	vec3 col = mix(deep_color.rgb, shallow_color.rgb, shallow);
	col = mix(col, vec3(0.60, 0.82, 0.97), fresnel * 0.55);

	vec2 uv1 = world_pos.xz * 0.045 + TIME * vec2(0.012, 0.006);
	vec2 uv2 = world_pos.xz * 0.062 + TIME * vec2(-0.008, 0.014);
	float c1 = texture(caustic_tex, uv1).a;
	float c2 = texture(caustic_tex, uv2).a;
	col += vec3(0.55, 0.82, 1.0) * (c1 * 0.26 + c2 * 0.20) * (0.45 + shallow * 0.55);
	float glint = pow(max(0.0, c1 * c2 * 2.2), 3.0);
	col += vec3(0.85, 0.96, 1.0) * glint * 0.55;

	if (rain_amount > 0.01) {
		vec2 rc = floor(world_pos.xz * 2.6);
		vec2 rf = fract(world_pos.xz * 2.6) - 0.5;
		float rh = hash21(rc);
		float rt = fract(TIME * 0.85 + rh);
		float ring = smoothstep(0.060, 0.0, abs(length(rf) - rt * 0.28));
		col += vec3(0.65, 0.85, 1.0) * ring * rain_amount * 0.16;
	}

	float horizon = smoothstep(40.0, 700.0, length(world_pos.xz - CAMERA_POSITION_WORLD.xz));
	col = mix(col, horizon_color.rgb, horizon * 0.7);

	float foam_noise = texture(caustic_tex, world_pos.xz * 0.14 + TIME * vec2(0.02, 0.03)).a;
	float foam = smoothstep(0.55, 0.04, diff + foam_noise * 0.10);
	foam *= smoothstep(0.02, 0.1, diff);
	col = mix(col, foam_color.rgb, clamp(foam * 0.85, 0.0, 1.0));

	ALBEDO = col;
	ALPHA = alpha;
}
