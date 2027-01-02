shader_type spatial;
// UV0 is authored in tools/blender/finish_masks.py. Local projection keeps
// the surface attached to the slide, detachable cell and sliding door halves.
uniform vec3 paint : source_color;
uniform bool bulkhead = false;
uniform bool rack = false;
uniform sampler2D patina : filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D abrasion : filter_linear_mipmap_anisotropic, repeat_enable;
varying vec3 local;
varying vec3 axis;

void vertex() {
	// World guns are batched a quarter-turn about Y in Outfitter.
	local = rack ? vec3(VERTEX.z,VERTEX.y,-VERTEX.x) : VERTEX;
	axis = abs(rack ? NORMAL.zyx : NORMAL);
}

float fastener(vec2 point, vec2 center) {
	vec2 d = point-center;
	float drip = .56* (1.-smoothstep(.001,.019,abs(d.x)))*smoothstep(0.,.2,-d.y);
	return max(.71*(1.-smoothstep(.022,.061,length(d))),drip*(1.-smoothstep(.05,.36,-d.y)));
}

void fragment() {
	int kind = int(UV.x*8.);
	float edge = step(.5,fract(UV.x*8.));
	float seed = UV.y;
	if (bulkhead) { seed += MODEL_MATRIX[0].x*.14+MODEL_MATRIX[0].z*.21; }
	vec3 pigment = bulkhead ? COLOR.rgb : paint;
	// Dominant plane on the machined flats. The shell grain runs along the bore.
	vec2 planar = axis.x>axis.y && axis.x>axis.z ? local.zy : (axis.y>axis.z ? local.zx : local.xy);
	vec2 uv = planar*(bulkhead ? 1.14 : 6.5) + vec2(seed,.63*seed);
	float dust = texture(patina,uv*.72).r;
	float cuts = texture(abrasion,uv).r;
	float grain = texture(abrasion,uv*vec2(.42,12.)).r;
	float scars = smoothstep(.456,.69,cuts);
	float rub = smoothstep(.36,.49,cuts)*smoothstep(.61,.83,dust);
	float wear = edge*smoothstep(.23,.52,cuts+.13*(seed-.5));
	float metal = .12;
	float rough = .59;
	float cavity = 0.;
	if (kind==0 || kind==1) {
		// Moulded elastomer. Fade the crosshatch before it aliases at range.
		vec2 cell = vec2(uv.x+uv.y,uv.x-uv.y)*(bulkhead ? 30. : 16.);
		float fade = 1.-smoothstep(.18,.53,length(fwidth(cell)));
		float ridges = smoothstep(.26,.48,max(abs(fract(cell.x)-.5),abs(fract(cell.y)-.5)))*fade;
		pigment *= (kind==0 ? .8 : .94-.45*ridges);
		rough = .83-.15*wear-.12*ridges;
		metal = 0.;
	} else if (kind==2 || kind==3) {
		pigment *= .51+.88*grain+.37*wear;
		metal = kind==3 ? .73 : .68;
		rough = .24+.27*grain+.12*cuts-.1*wear;
	} else {
		// Paint wears through first at the exposed bevels.
		float chips = clamp(wear+scars*(bulkhead ? .58 : .8),0.,1.);
		if (kind==5 && !bulkhead) { pigment *= .43+.16*dust; }
		if (kind==6) { pigment *= vec3(.49,.59,.53); }
		// Broken safety bands screen printed across the front of the sliding jacket.
		if (!bulkhead && (kind==5 || kind==6)) {
			float mark = -local.z - .22*local.y;
			float stripe = smoothstep(.087,.088,mark)*(1.-smoothstep(.101,.102,mark));
			stripe += smoothstep(.106,.107,mark)*(1.-smoothstep(.111,.112,mark));
			stripe *= smoothstep(.026,.035,abs(local.x))*smoothstep(.0,.02,local.y);
			pigment = mix(pigment,kind==5 ? vec3(.017,.032,.046) : vec3(.86,.49,.12),stripe*(1.-rub));
		}
		pigment = mix(pigment,vec3(.106,.126,.145),chips);
		rough = mix(kind==5 ? .48 : .56,.32,chips);
		metal = mix(.09,.61,chips);
	}
	if (bulkhead) {
		vec2 panel = vec2(local.x,abs(local.y-1.75));
		float grime = (1.-smoothstep(.04,.67,local.y))*(1.05-.72*dust);
		float latch = 1.-smoothstep(.18,.51,distance(panel,vec2(2.,0.)));
		vec2 plate = vec2(panel.x,local.y-1.75);
		float side = sign(plate.y);
		float sockets = max(max(fastener(plate,vec2(.437,side*.459)),fastener(plate,vec2(.438,side*1.457))),
		                    max(fastener(plate,vec2(1.176,side*.494)),fastener(plate,vec2(1.458,side*1.273))));
		cavity = clamp(grime+.42*sockets*(.52+cuts)+.23*latch,0.,.78);
		// Alignment dashes on the outer rails are rubbed away at hand height.
		if (kind==4 && panel.x<.4 && axis.z>.9) {
			float bars = step(.78,fract(panel.y*8.))*step(.326,panel.x);
			pigment *= 1.-.83*bars*(1.-scars);
		}
		pigment *= 1.-cavity;
	}
	ALBEDO = pigment*(.42+.63*dust+.18*cuts+.09*seed-.11*rub);
	METALLIC = metal;
	ROUGHNESS = clamp(rough+.24*(.73-dust)+.17*cavity+.12*scars,.19,.95);
	EMISSION = ALBEDO*(bulkhead ? .102 : .17);
	if (kind==7) {
		ALBEDO = paint;
		EMISSION = paint*(bulkhead ? 2.8 : 1.55);
	}
}
