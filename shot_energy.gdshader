shader_type spatial;
render_mode blend_add, unshaded, cull_disabled, depth_draw_never, shadows_disabled, fog_disabled;
uniform vec3 tint : source_color;
uniform float energy = 1.;
void fragment() {
	ALBEDO = mix(tint,vec3(1.),UV.x)*1.85;
	ALPHA = (1.-UV.y)*energy;
}
