shader_type spatial;
render_mode unshaded, blend_add, cull_disabled, depth_draw_never, shadows_disabled, fog_disabled;

uniform vec3 tint : source_color;
varying vec2 coord;
varying float strength;

void vertex() {
	// Reuse the Blender light profile as a tiny camera-facing disc.
	coord = vec2(VERTEX.x, VERTEX.y * 2.0 + 1.0);
	vec3 p = MODEL_MATRIX[3].xyz;
	float id = float(INSTANCE_ID);
	float age = fract(id * .618 + TIME * (.026 + .009 * sin(id)));
	p.y += 4.6 * age;
	p.xz += .27 * vec2(sin(id + TIME * .46), cos(id * 1.31 + TIME * .55));
	vec4 eye = VIEW_MATRIX * vec4(p, 1.);
	float d = length(eye.xyz);
	float radius = (.011 + .005 * sin(id * 4.1)) * clamp(d * .16, .6, 1.75);
	eye.xy += coord * radius;
	POSITION = PROJECTION_MATRIX * eye;
	strength = smoothstep(.0,.23,age) * (1.-smoothstep(.76,1.,age))
		* smoothstep(1.6,4.,d) * (1.-smoothstep(13.,23.,d));
}
void fragment() {
	ALBEDO = tint;
	ALPHA = strength * (1.-smoothstep(.05,1.,length(coord))) * .74;
}
