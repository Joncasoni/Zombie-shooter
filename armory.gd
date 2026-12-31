extends Node3D

const Plasma = preload("res://plasma.gd")
const GRAPHITE := Color("222b34")
const EDGE := Color("8999a5")
const CERAMIC := Color("d0d3cb")
const BLACK := Color("0c141b")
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
			mat.emission_energy_multiplier = 1.45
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
	for i in 6:
		var r := box(Vector3(-0.023+i*0.0092,0.012,0.031),Vector3(0.0056,0.019,0.002),trim,true,slider)
		r.rotation.z = -0.19
		cells.append(r)
	for side in [-1,1]:
		var s := float(side)
		barrel(Vector3(0.032*s,-0.007,0.031),0.003,0.002,EDGE,false,slider)
		box(Vector3(0.037*s,0.068,0),Vector3(0.023,0.028,0.023),BLACK,false,slider)
		barrel(Vector3(0.037*s,0.073,0.013),0.0045,0.003,trim,true,slider)
		box(Vector3(0.061*s,0.005,-0.082),Vector3(0.004,0.052,0.105),GRAPHITE,false,slider)
		for i in 6:
			box(Vector3(0.064*s,0.009,-0.042-0.015*i),Vector3(0.004,0.034,0.006),EDGE,false,slider).rotation.x=0.32
		box(Vector3(0.066*s,-0.011,-d*0.74),Vector3(0.004,0.037,d*0.29),BLACK)
		box(Vector3(0.069*s,-0.01,-d*0.74),Vector3(0.003,0.009,d*0.21),trim,true)
		box(Vector3(0.058*s,-0.043,-0.082),Vector3(0.006,0.006,0.142),trim,true,slider)
		for j in tier:
			box(Vector3(0.061*s,0.025,-0.145+j*0.009),Vector3(0.004,0.016,0.004),trim,true,slider)
	box(Vector3(0,0.065,-d+0.05),Vector3(0.016,0.048,0.025),BLACK)
	box(Vector3(0,0.079,-d+0.036),Vector3(0.006,0.017,0.004),trim,true)
	for k in 6:
		box(Vector3(0,0.061,-0.047-k*0.017),Vector3(0.065,0.009,0.01),GRAPHITE,false,slider)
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
