extends Node3D

const Plasma = preload("res://plasma.gd")
const GRAPHITE := Color("596571")
const EDGE := Color("bac4cd")
const CERAMIC := Color("adb3ae")
const BLACK := Color("242d36")
const COPPER := Color("de8041")
const STEEL := Color("798692")
const INK := Color("0d171f")
const LENGTH := [0.35,0.61,0.75,0.45,0.81,0.65,0.71,0.64]
const CASING := [CERAMIC,Color("597974"),Color("ad5437"),Color("946374"),Color("929bb6"),Color("cd7743"),Color("7b805d"),Color("aca1c9")]
var cells := []
var metal := {}
var slider := Node3D.new()

func finish(m: MeshInstance3D, pos: Vector3, color: Color, lit:=false, mount: Node3D=self):
	var key := color.to_html()+str(lit)
	if not metal.has(key):
		var mat := StandardMaterial3D.new()
		mat.albedo_color = color
		mat.metallic = 0.14 if color==CERAMIC else 0.42
		mat.roughness = 0.39
		if lit:
			mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
			mat.emission_enabled = true
			mat.emission = color
			mat.emission_energy_multiplier = 1.18
		elif color!=INK and color!=BLACK:
			# Local-space projection keeps the finish locked to the slide as it recoils.
			mat.albedo_texture = preload("res://art/hull.webp")
			mat.uv1_triplanar = true
			mat.uv1_triplanar_sharpness = 5.0
			mat.uv1_scale = Vector3.ONE * (5.5 if color==CERAMIC else 9.0)
			mat.uv1_offset = Vector3(0.41,0.45,0.24)
			mat.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS_ANISOTROPIC
			mat.metallic = 0.22 if color==CERAMIC else 0.58
			mat.roughness = 0.47 if color==CERAMIC else 0.36
			mat.emission_enabled = true
			mat.emission = color
			mat.emission_energy_multiplier = 0.38
		metal[key] = mat
	m.material_override = metal[key]
	m.position = pos
	m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	mount.add_child(m)
	return m

func box(pos: Vector3,dims: Vector3,color: Color,lit:=false,mount: Node3D=self) -> MeshInstance3D:
	var m := MeshInstance3D.new()
	m.mesh = BoxMesh.new()
	m.mesh.size = dims
	return finish(m,pos,color,lit,mount)

func barrel(pos: Vector3,r: float,depth: float,color: Color,lit:=false,mount: Node3D=self):
	var m := MeshInstance3D.new()
	var tube := CylinderMesh.new()
	tube.top_radius = r
	tube.bottom_radius = r
	tube.height = depth
	tube.radial_segments = 16
	m.mesh = tube
	m.rotation.x = PI/2
	return finish(m,pos,color,lit,mount)

# Extrude a chamfered cross-section along the bore. End faces have separate normals.
func shell(pos: Vector3,w: float,h: float,d: float,c: float,paint: Color,mount: Node3D=self):
	var x := w/2
	var y := h/2
	var profile := [Vector2(x-c,y),Vector2(x,y-c),Vector2(x,-y+c),Vector2(x-c,-y),
		Vector2(-x+c,-y),Vector2(-x,-y+c),Vector2(-x,y-c),Vector2(-x+c,y)]
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	st.set_smooth_group(-1)
	for i in 8:
		var a: Vector2 = profile[i]
		var b: Vector2 = profile[(i+1)%8]
		var u := Vector3(a.x,a.y,d*0.5)
		var v := Vector3(b.x,b.y,d*0.5)
		var back := Vector3.FORWARD*d
		for point in [Vector3.BACK*d*0.5,u,v,Vector3.FORWARD*d*0.5,v+back,u+back,u,u+back,v,v,u+back,v+back]:
			st.add_vertex(point)
	st.generate_normals()
	var m := MeshInstance3D.new()
	m.mesh = st.commit()
	return finish(m,pos,paint,false,mount)

func build(gun: int,tier: int):
	add_child(slider)
	var d: float = LENGTH[gun]
	var trim: Color = Plasma.COLORS[gun]
	var paint: Color = CASING[gun]
	var pump := gun in [2,5]
	var scope := gun in [4,6,7]
	# Breech, lower chassis and recoil shroud.
	shell(Vector3(0,-0.069,-0.07),0.103,0.107,0.204,0.019,GRAPHITE)
	shell(Vector3(0,-0.12,0.013),0.078,0.18,0.102,0.013,BLACK).rotation.x = -0.32
	shell(Vector3(0,0,-d*0.46),0.111,0.113,d,0.022,GRAPHITE,slider)
	shell(Vector3(0,0.008,-0.08),0.121,0.106,0.163,0.018,paint,slider)
	shell(Vector3(0,-0.012,-d*0.74),0.132,0.118,d*0.36,0.023,paint)
	shell(Vector3(0,0.012,0.005),0.107,0.094,0.033,0.017,BLACK,slider)
	shell(Vector3(0,0.01,0.021),0.087,0.068,0.007,0.011,EDGE,slider)
	shell(Vector3(0,0.01,0.026),0.081,0.061,0.008,0.01,BLACK,slider)
	barrel(Vector3(0,0,-d),0.047,0.143,GRAPHITE)
	barrel(Vector3(0,0,-d-0.04),0.048,0.014,trim,true)
	# Protected glass charge gauge with individual recessed segments.
	shell(Vector3(0,0.01,0.031),0.074,0.051,0.004,0.007,INK,slider)
	for i in 6:
		var cell_pos := Vector3(-0.023+i*0.0092,0.005,0.034)
		box(cell_pos,Vector3(0.0074,0.013,0.001),GRAPHITE,false,slider)
		var r := box(cell_pos+Vector3.BACK*0.001,Vector3(0.005,0.01,0.001),trim,true,slider)
		cells.append(r)
	var mark := Label3D.new()
	mark.text = "PIP   /   09" if gun==0 else "RLY   /   0%d"%gun
	mark.font_size = 64
	mark.pixel_size = 0.00019
	mark.outline_size = 0
	mark.modulate = Color("c0cbd0")
	mark.position = Vector3(0,0.022,0.034)
	slider.add_child(mark)
	for side in [-1,1]:
		var s := float(side)
		# Offset dovetail sights. Thin luminous indices leave the centre clear.
		shell(Vector3(0.036*s,0.066,0.0),0.027,0.032,0.034,0.006,STEEL,slider)
		shell(Vector3(0.036*s,0.066,0.017),0.023,0.027,0.004,0.005,BLACK,slider)
		box(Vector3(0.031*s,0.073,0.02),Vector3(0.004,0.009,0.002),trim,true,slider)
		barrel(Vector3(0.039*s,0.063,0.02),0.0032,0.002,EDGE,false,slider)
		for y in [-0.014,0.035]:
			var at := Vector3(0.045*s,y,0.023)
			barrel(at,0.0058,0.004,STEEL,false,slider)
			barrel(at+Vector3.BACK*0.002,0.0033,0.001,INK,false,slider)
		box(Vector3(0.061*s,0.005,-0.082),Vector3(0.004,0.052,0.105),INK,false,slider)
		for i in 6:
			box(Vector3(0.064*s,0.006,-0.042-0.015*i),Vector3(0.005,0.037,0.006),STEEL,false,slider).rotation.x=0.32
		box(Vector3(0.066*s,-0.011,-d*0.74),Vector3(0.004,0.037,d*0.29),BLACK)
		box(Vector3(0.069*s,-0.01,-d*0.74),Vector3(0.003,0.005,d*0.21),trim,true)
		for j in tier:
			box(Vector3(0.061*s,0.025,-0.145+j*0.009),Vector3(0.004,0.016,0.004),trim,true,slider)
	shell(Vector3(0,0.065,-d+0.05),0.019,0.048,0.025,0.005,BLACK)
	box(Vector3(0,0.079,-d+0.065),Vector3(0.005,0.015,0.004),trim,true)
	shell(Vector3(0,0.061,-0.083),0.065,0.009,0.135,0.004,BLACK,slider)
	for k in 6:
		shell(Vector3(0,0.066,-0.043-k*0.017),0.066,0.009,0.011,0.004,GRAPHITE,slider)
	if gun==0:
		pip_details(trim)
	if gun:
		shell(Vector3(0,-0.114,-0.198),0.087,0.204,0.118,0.013,BLACK).rotation.x=0.16
		for i in 7:
			barrel(Vector3(0,0,-0.196-i*0.026),0.076,0.012,trim if i%3==0 else GRAPHITE,i%3==0)
	if pump:
		barrel(Vector3(0,-0.078,-d*0.78),0.042,d*0.62,GRAPHITE)
		for k in 8:
			barrel(Vector3(0,-0.079,-0.37-k*0.021),0.057,0.015,BLACK)
	if scope:
		for side in [-1,1]:
			box(Vector3(side*0.054,0.116,-0.16),Vector3(0.014,0.12,0.045),GRAPHITE)
		shell(Vector3(0,0.179,-0.16),0.124,0.022,0.048,0.008,GRAPHITE)
	if gun==6:
		shell(Vector3(-0.06,-0.13,-0.19),0.226,0.159,0.168,0.021,paint)
	# Glove and wrist seal
	barrel(Vector3(0.025,-0.151,0.103),0.087,0.105,BLACK).rotation.x = 1.09
	barrel(Vector3(0.025,-0.17,0.15),0.09,0.038,GRAPHITE).rotation.x = 1.09
	for i in 4:
		shell(Vector3(-0.032,-0.081-i*0.023,0.014),0.086,0.027,0.099,0.009,GRAPHITE)
	if gun:
		shell(Vector3(-0.041,-0.102,-0.335),0.16,0.132,0.18,0.042,BLACK)
		for i in 4:
			shell(Vector3(-0.084,-0.06,-0.29-i*0.031),0.054,0.09,0.033,0.014,GRAPHITE)

func show_charge(fraction: float,kick: float):
	slider.position.z = 0.036*kick
	for i in cells.size():
		cells[i].visible = i < ceilf(6*fraction)

func pip_details(trim: Color):
	# Heat jacket and ceramic muzzle guard, linked by a pair of exposed conduits.
	shell(Vector3(0,0.003,-0.169),0.136,0.127,0.027,0.026,BLACK,slider)
	shell(Vector3(0,0.003,-0.167),0.138,0.129,0.012,0.027,COPPER,slider)
	shell(Vector3(0,-0.009,-0.329),0.134,0.124,0.019,0.022,STEEL)
	shell(Vector3(0,-0.006,-0.355),0.128,0.116,0.034,0.021,BLACK)
	barrel(Vector3(0,0,-0.376),0.054,0.012,COPPER)
	shell(Vector3(0,0.052,-0.242),0.061,0.019,0.092,0.008,BLACK)
	for i in 5:
		box(Vector3(0,0.062,-0.207-i*0.015),Vector3(0.042,0.003,0.006),STEEL)
	for sign_x in [-1.0,1.0]:
		var s := float(sign_x)
		shell(Vector3(s*0.056,-0.041,-0.079),0.022,0.026,0.145,0.007,BLACK,slider)
		barrel(Vector3(s*0.064,-0.036,-0.078),0.004,0.129,COPPER,false,slider)
		shell(Vector3(s*0.057,0.004,-0.007),0.025,0.073,0.025,0.008,STEEL,slider)
		barrel(Vector3(s*0.058,0.01,0.007),0.006,0.004,INK,false,slider)
		barrel(Vector3(s*0.058,0.01,0.009),0.003,0.003,COPPER,false,slider)
		box(Vector3(s*0.068,0.022,-0.25),Vector3(0.004,0.012,0.082),GRAPHITE)
		for k in 3:
			box(Vector3(s*0.071,0.023,-0.234-k*0.016),Vector3(0.003,0.009,0.008),COPPER).rotation.x=0.37
		shell(Vector3(s*0.04,0.05,-0.083),0.014,0.022,0.113,0.006,STEEL,slider)
		barrel(Vector3(s*0.04,0.06,-0.088),0.002,0.091,trim,true,slider)
