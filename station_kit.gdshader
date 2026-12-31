shader_type spatial;
uniform vec3 light_color : source_color;
uniform sampler2D wear_map : filter_linear_mipmap, repeat_enable;
varying vec3 p;
varying vec3 w;
void vertex() {
	p = VERTEX * .83;
	w = pow(abs(NORMAL),vec3(4.));
}
void fragment() {
	vec3 axis = w / max(.0001, dot(w,vec3(1.)));
	float wear = dot(axis,vec3(texture(wear_map,p.yz).r,texture(wear_map,p.zx).r,texture(wear_map,p.xy).r));
	vec3 finish = COLOR.rgb*(.77+.43*wear);
	ALBEDO = mix(finish,light_color,UV.x);
	METALLIC = .38;
	ROUGHNESS = .29+.47*wear;
	EMISSION = finish*(.11+UV.y*1.5) + light_color*UV.x*2.8;
}
