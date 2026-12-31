shader_type spatial;
render_mode unshaded, blend_add, depth_draw_never, shadows_disabled;
uniform float elapsed = 0.;
varying vec3 pos;
void vertex(){
	pos = (MODEL_MATRIX * vec4(VERTEX,1.)).xyz;
}
void fragment(){
	float lane = clamp(floor((5.98-pos.y)/.43),0.,2.);
	float band = abs(pos.y-(5.77-.43*lane));
	float front = (elapsed-.48-.09*lane)*4.5;
	float delta = front-abs(pos.x)+2.18;
	float wave = mod(delta,9.);
	float trace = 1.-smoothstep(.018,.045,band);
	float flash = 1.-smoothstep(.0,1.86,wave);
	ALBEDO = vec3(.12,1.,.84);
	ALPHA = smoothstep(0.,.21,delta)*trace*(.52+2.4*flash);
}
