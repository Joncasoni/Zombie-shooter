shader_type spatial;
uniform sampler2D hide_map : source_color, filter_linear_mipmap, repeat_enable;
uniform vec3 shell : source_color;
uniform vec3 tissue : source_color;
uniform vec3 signal_color : source_color;
uniform float life = 1.0;
uniform float flare = 0.0;
uniform float impact = 0.0;
varying vec3 surface_pos;
varying vec3 weights;
void vertex() {
	surface_pos = VERTEX * 1.65;
	weights = pow(abs(NORMAL),vec3(4.0));
}
void fragment() {
	int region = int(UV.x * 8.0);
	vec3 w = weights / max(dot(weights,vec3(1.0)),0.001);
	vec3 grain = texture(hide_map,surface_pos.yz).rgb*w.x + texture(hide_map,surface_pos.xz).rgb*w.y + texture(hide_map,surface_pos.xy).rgb*w.z;
	float noise = dot(grain,vec3(0.333));
	float rim = pow(1.0-clamp(dot(NORMAL,VIEW),0.0,1.0),3.0);
	vec3 pigment = shell;
	float shine = 0.26;
	if (region == 1) {pigment = mix(shell,vec3(.36,.38,.41),.29);}
	if (region == 2) {pigment = tissue; shine = .52;}
	if (region == 3) {pigment = vec3(.92,.77,.52); shine = .27;}
	if (region == 5) {pigment = vec3(.023,.011,.019); shine = .22;}
	ALBEDO = pigment * clamp(.56+noise*1.65,.59,1.07);
	ROUGHNESS = clamp(shine+(noise-.11)*.52,.19,.69);
	METALLIC = region<2 ? .18 : .0;
	EMISSION = pigment * (.045 + rim*.16);
	EMISSION += signal_color * impact * life * (0.055 + rim * 0.85 + max(noise - .14, 0.0));
	if (region == 4 || region == 6) {
		ALBEDO = signal_color*.75;
		EMISSION = signal_color * (region == 4 ? 1.65 : .51) * life * (1.0+flare+impact*1.4);
	}
}
