shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never, shadows_disabled;
varying vec2 footprint;

void vertex() {
	// Shared Blender scatter card, laid flat over the deck.
	footprint = vec2(VERTEX.x, VERTEX.y*2.0+1.0);
	VERTEX = vec3(footprint.x, 0.0, footprint.y);
}
void fragment() {
	vec2 p = footprint;
	float soft = 1.0-smoothstep(0.05,1.0,length(p));
	p.x = abs(p.x)-0.26;
	float heel = 1.0-smoothstep(0.02,0.38,length(p*vec2(1.45,0.85)));
	ALBEDO = vec3(0.002,0.004,0.008);
	ALPHA = soft*0.54+heel*0.36;
}
