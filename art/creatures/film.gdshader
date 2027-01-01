shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never;
uniform vec3 tint : source_color;
uniform float bloom = 0.0;
uniform float heat = 1.0;

void fragment(){
	float radial = UV.x;
	float rim = smoothstep(0.58,0.93,radial);
	float lace = pow(abs(sin(radial*13.0)),8.0);
	float bead = 1.0-step(0.1,UV.y);
	ALBEDO = tint*(0.085+0.10*rim+heat*(0.12+rim*0.54+bead*0.4+lace*0.15));
	ALPHA = (1.0-smoothstep(bloom-0.14,bloom,radial))*0.86;
}
