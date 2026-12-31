shader_type spatial;
render_mode unshaded, blend_add, cull_disabled, depth_draw_never, fog_disabled;

// Face the viewer around the shaft's fixed longitudinal axis.
uniform float strength;
varying float visibility;
void vertex() {
	vec3 axis = MODEL_MATRIX[1].xyz;
	vec3 origin = MODEL_MATRIX[3].xyz;
	vec3 eye = CAMERA_POSITION_WORLD - origin;
	vec3 across = cross(axis, normalize(eye));
	visibility = smoothstep(0.05, 0.6, length(across)) * smoothstep(0.25, 1.7, length(cross(axis, eye)));
	vec3 pos = origin + axis * VERTEX.y + across * VERTEX.x / max(length(across), 0.001);
	POSITION = PROJECTION_MATRIX * VIEW_MATRIX * vec4(pos, 1.0);
}
void fragment() {
	float radial = abs(2.0 * UV.x - 1.0);
	float density = pow(1.0 - radial * radial, 3.0);
	float fade = smoothstep(0.0, 0.11, UV.y) * pow(1.0 - UV.y, 1.4);
	ALBEDO = vec3(1.0, 0.53, 0.26);
	ALPHA = density * fade * visibility * strength;
}
