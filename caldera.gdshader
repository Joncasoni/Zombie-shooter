shader_type spatial;
uniform sampler2D mineral : source_color, repeat_enable, filter_linear_mipmap;
varying vec3 rock;
void vertex() { rock=VERTEX; }
void fragment() {
	float grain=texture(mineral,vec2(rock.x+.76*rock.z,rock.y)*.24).r;
	float band=sin(rock.y*9.+.28*rock.x+grain*4.);
	ALBEDO=COLOR.rgb*(.81+grain*.59+band*.085);
	ROUGHNESS=.95;
	EMISSION=COLOR.rgb*vec3(.26,.14,.13);
}
