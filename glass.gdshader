shader_type spatial;
render_mode cull_disabled, blend_mix, depth_draw_never;
uniform bool live = false;
uniform sampler2D film : repeat_enable, filter_linear_mipmap;
varying vec3 world;
void vertex(){world=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;}
void fragment(){
	float edge = min(min(UV.x,1.-UV.x)*2.5,min(UV.y,1.-UV.y));
	float rim = pow(1.-abs(dot(NORMAL,VIEW)),3.);
	// Project the reflected sightline onto a virtual ceiling at the height
	// of station luminaires. No reflection camera or copied scene.
	vec3 ray = mat3(INV_VIEW_MATRIX)*reflect(-VIEW,NORMAL);
	float travel = max(0.,6.95-world.y)/max(.035,ray.y);
	vec2 ceiling = world.xz+ray.xz*travel;
	vec2 cell = abs(fract(ceiling/vec2(5.,4.))-.5);
	float lamp = (1.-smoothstep(.012,.045,cell.y))*(1.-smoothstep(.19,.24,cell.x));
	lamp *= smoothstep(.12,.24,ray.y)*(1.-smoothstep(7.,15.,travel))*(1.-smoothstep(6.5,6.95,world.y));
	float seal = 1.-smoothstep(.0,.07,edge);
	float grime = texture(film,UV*vec2(4.,1.6)).r;
	vec3 tint = live ? vec3(.49,.84,1.) : vec3(1.,.42,.16);
	ALBEDO = vec3(.14,.32,.42);
	ROUGHNESS = .13+.25*seal*grime;
	EMISSION = vec3(.055,.125,.17)+tint*lamp*(live?.58:.31);
	ALPHA = .066+.28*rim+(.11+.22*grime)*seal+.12*lamp;
}
