shader_type spatial;
uniform sampler2D grit : repeat_enable, filter_linear_mipmap;
uniform bool live = false;
varying vec3 point;
void vertex() { point = VERTEX; }
void fragment() {
	vec2 coord = point.xy + point.z * vec2(.37,.71);
	float wear = texture(grit,coord*.44).r;
	bool lamp = abs(UV.x-.25)<.05;
	bool canvas = UV.x>.4;
	float lint = canvas ? .86+.14*sin(540.*coord.y) : 1.;
	ALBEDO = COLOR.rgb * (.72+.52*wear) * lint;
	METALLIC = canvas ? .0 : .54;
	ROUGHNESS = canvas ? .87 : .31+.31*wear;
	if (lamp) {
		float pulse = smoothstep(.70,1.,cos(point.y*2.3-TIME*2.6));
		EMISSION = COLOR.rgb * (live ? 1.7+.65*pulse : .32);
	}
}
