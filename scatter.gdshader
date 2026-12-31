shader_type spatial;
render_mode unshaded, blend_add, cull_disabled, depth_draw_never, shadows_disabled, fog_disabled;

uniform vec3 tint : source_color;
uniform float height;
varying vec2 profile;
varying float fade;

void vertex() {
	profile = vec2(VERTEX.x, -VERTEX.y);
	vec3 origin = MODEL_MATRIX[3].xyz;
	vec3 eye = CAMERA_POSITION_WORLD - origin;
	vec3 right = vec3(eye.z, 0., -eye.x) / max(length(eye.xz), .001);
	fade = smoothstep(1.0, 4.0, length(eye.xz)) * (1.0 - smoothstep(17., 28., length(eye.xz)));
	vec3 point = origin + right * profile.x * mix(.65, 2.85, profile.y);
	point.y -= height * profile.y;
	POSITION = PROJECTION_MATRIX * VIEW_MATRIX * vec4(point, 1.);
}

void fragment() {
	float edge = 1. - smoothstep(.0, 1., abs(profile.x));
	float falloff = smoothstep(.0, .12, profile.y) * (1. - smoothstep(.06, 1., profile.y));
	vec2 p = profile * vec2(14., 32.) + TIME * vec2(.13, -.34);
	vec2 cell = floor(p);
	float seed = fract(sin(dot(cell, vec2(33.21, 74.57))) * 8461.7);
	float dust = smoothstep(.78, 1., seed) * (1. - smoothstep(.0, .092, length(fract(p) - vec2(.5))));
	ALBEDO = tint;
	ALPHA = fade * edge * falloff * (.16 + dust * .75);
}
