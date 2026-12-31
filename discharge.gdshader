shader_type spatial;
render_mode blend_add, unshaded, cull_disabled, depth_draw_never, shadows_disabled;
uniform float age;
void fragment() {
	float edge = pow(1.0-abs(dot(NORMAL, VIEW)), 3.);
	float lattice = smoothstep(.88,1.,sin((VERTEX.y+age)*25.));
	ALBEDO = mix(vec3(.02,.48,1.),vec3(.6,1.,1.),edge);
	ALPHA = (edge*.8 + lattice*.11 + .025)*(1.-age);
}
