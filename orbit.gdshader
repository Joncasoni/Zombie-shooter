shader_type spatial;
render_mode unshaded, depth_draw_never, fog_disabled;
void fragment() {
	float edge = pow(1.0-clamp(dot(NORMAL, VIEW), 0.0, 1.0), 1.7);
	float band = fract(UV.y * 24.0 - TIME * 0.42);
	float scan = smoothstep(0.73,0.92,band) * (1.0-smoothstep(0.92,1.0,band));
	ALBEDO = mix(vec3(0.004,0.085,0.115),vec3(0.10,0.92,0.79),edge + scan*0.09);
	ALPHA = 0.78+edge*0.18;
}
