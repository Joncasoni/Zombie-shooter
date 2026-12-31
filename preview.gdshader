shader_type spatial;
render_mode unshaded, shadows_disabled;
uniform vec4 hue : source_color;

void fragment() {
	// Edge light and a slow scan across the physical model make small parts legible.
	float rim = pow(1.0 - max(dot(NORMAL, VIEW), 0.0), 2.0);
	float key = max(dot(NORMAL, normalize(vec3(-0.36, 0.78, 0.49))), 0.0);
	float sweep = smoothstep(0.91, 1.0, cos(VERTEX.y*17.0 - TIME*2.4));
	float bands = 0.94 + 0.06*sin(FRAGCOORD.y*2.1);
	ALBEDO = hue.rgb * (0.23 + 0.89*key + 0.28*sweep) * bands
		+ mix(hue.rgb, vec3(1.0), 0.48)*rim*0.98;
}
