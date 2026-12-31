shader_type spatial;
render_mode cull_disabled, blend_mix, depth_draw_never;
void fragment(){
	float edge = min(min(UV.x,1.-UV.x)*2.5,min(UV.y,1.-UV.y));
	float rim = pow(1.-abs(dot(NORMAL,VIEW)),3.);
	float line = smoothstep(.983,1.,sin(23.*UV.x+5.*UV.y));
	ALBEDO = vec3(.19,.48,.61);
	ROUGHNESS = .17;
	EMISSION = vec3(.075,.19,.24);
	ALPHA = .12+.35*rim+.26*(1.-smoothstep(.0,.055,edge))+.045*line;
}
