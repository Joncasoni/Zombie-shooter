shader_type spatial;
render_mode unshaded, blend_add, cull_disabled, depth_draw_never, shadows_disabled, fog_disabled;
uniform vec3 hue : source_color;
uniform vec3 direction;
varying vec2 profile;
varying float fade;

void vertex() {
	profile = vec2(VERTEX.x,-VERTEX.y);
	vec3 source = MODEL_MATRIX[3].xyz;
	vec3 sight = CAMERA_POSITION_WORLD-source;
	vec3 across = cross(direction,sight);
	float dist = length(across);
	across /= max(dist,0.001);
	fade = smoothstep(1.8,5.0,dist)*(1.0-smoothstep(13.,22.,length(sight)));
	vec3 point = source + direction*profile.y*8.0 + across*profile.x*mix(.58,2.45,profile.y);
	POSITION = PROJECTION_MATRIX*VIEW_MATRIX*vec4(point,1.);
}
void fragment() {
	float edge = 1.-smoothstep(.0,1.,abs(profile.x));
	float beam = smoothstep(.0,.08,profile.y)*(1.-smoothstep(.1,1.,profile.y));
	ALBEDO = hue;
	ALPHA = .093*fade*edge*beam;
}
