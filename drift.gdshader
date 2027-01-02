shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never;
uniform sampler2D billow : repeat_enable, filter_linear_mipmap;
varying vec3 sand;
void vertex(){ sand=VERTEX+vec3(0.,2.8,0.); }
void fragment(){
	// A continuous band outside the rails. Both wind layers loop at 3600 s.
	vec2 p=vec2(atan(sand.x,sand.z)*1.59154943, sand.y*.19);
	float broad=texture(billow,p-vec2(TIME/90.,0.)).r;
	float fine=texture(billow,p*vec2(3.,1.7)-vec2(TIME/24.,0.)).r;
	float veil=1.-smoothstep(.2,1.+broad*4.2,sand.y);
	ALBEDO=vec3(.94,.56,.33);
	ALPHA=veil*(.04+.21*broad+.105*fine);
}
