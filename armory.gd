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
var magazine: Node3D
var mag_rest := Vector3.ZERO
var pump_grip: Node3D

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
	if gun==1:
		bandrunner()
		return
	var d: float = LENGTH[gun]
	var trim: Color = Plasma.COLORS[gun]
	var paint: Color = CASING[gun]
	# Breech, lower chassis and recoil shroud.
	shell(Vector3(0,-0.069,-0.07),0.103,0.107,0.204,0.019,GRAPHITE)
	shell(Vector3(0,-0.12,0.013),0.078,0.18,0.102,0.013,BLACK).rotation.x = -0.32
	shell(Vector3(0,0,-d*0.46),0.111,0.113,d,0.022,GRAPHITE,slider)
	shell(Vector3(0,0.008,-0.08),0.121,0.106,0.163,0.018,paint,slider)
	if gun==0:
		shell(Vector3(0,-0.012,-d*0.74),0.132,0.118,d*0.36,0.023,paint)
	shell(Vector3(0,0.012,0.005),0.107,0.094,0.033,0.017,BLACK,slider)
	shell(Vector3(0,0.01,0.021),0.087,0.068,0.007,0.011,EDGE,slider)
	shell(Vector3(0,0.01,0.026),0.081,0.061,0.008,0.01,BLACK,slider)
	if gun not in [2,5]:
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
	mark.text = ["PIP   /   09","BAND  32","HJ   /   8","CC  42","FT   /   14","SM   12","GH   72","NC   40"][gun]
	mark.font_size = 64
	mark.pixel_size = 0.00019
	mark.outline_size = 0
	mark.modulate = Color("c0cbd0")
	mark.position = Vector3(0,0.022,0.034)
	slider.add_child(mark)
	for side in [-1,1]:
		var s := float(side)
		if gun==0:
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
		if gun==0:
			box(Vector3(0.066*s,-0.011,-d*0.74),Vector3(0.004,0.037,d*0.29),BLACK)
			box(Vector3(0.069*s,-0.01,-d*0.74),Vector3(0.003,0.005,d*0.21),trim,true)
		for j in tier:
			box(Vector3(0.061*s,0.025,-0.145+j*0.009),Vector3(0.004,0.016,0.004),trim,true,slider)
	if gun==0:
		shell(Vector3(0,0.065,-d+0.05),0.019,0.048,0.025,0.005,BLACK)
		box(Vector3(0,0.079,-d+0.065),Vector3(0.005,0.015,0.004),trim,true)
	shell(Vector3(0,0.061,-0.083),0.065,0.009,0.135,0.004,BLACK,slider)
	for k in 6:
		shell(Vector3(0,0.066,-0.043-k*0.017),0.066,0.009,0.011,0.004,GRAPHITE,slider)
	load_pack(gun,trim)
	match gun:
		0: pip_details(trim)
		2: hatchjaw(trim,paint)
		3: chattercoil(trim,paint)
		4: fartrace(trim,paint)
		5: sunmaul(trim,paint)
		6: gridhammer(trim,paint)
		7: null_choir(trim,paint)
	for group in [slider,magazine,pump_grip,self]:
		merge_hardware(group)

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
	# Floating ceramic bridge with a visible split slide and a locking cam.
	for s in [-1.0,1.0]:
		shell(Vector3(s*0.052,0.041,-0.089),0.026,0.028,0.119,0.008,CERAMIC,slider)
		shell(Vector3(s*0.053,0.038,-0.02),0.023,0.03,0.013,0.006,COPPER,slider)
		for j in 4:
			shell(Vector3(s*0.061,0.018,-0.077-j*0.019),0.015,0.054,0.01,0.004,CERAMIC,slider).rotation.x = 0.32
		shell(Vector3(s*0.04,0.05,-0.258),0.027,0.02,0.078,0.008,CERAMIC)
		for j in 3:
			box(Vector3(0.04*s,0.061,-0.24-j*0.016),Vector3(0.018,0.004,0.008),INK)
		shell(Vector3(s*0.043,-0.029,0.014),0.025,0.018,0.038,0.006,CERAMIC,slider)
		barrel(Vector3(s*0.043,-0.029,0.034),0.005,0.004,BLACK,false,slider)
		shell(Vector3(s*0.019,-0.027,0.021),0.018,0.008,0.013,0.003,COPPER,slider)
	shell(Vector3(0,0.063,-0.095),0.035,0.017,0.123,0.006,INK,slider)
	shell(Vector3(0,0.071,-0.094),0.018,0.007,0.109,0.003,COPPER,slider)
	box(Vector3(0,0.075,-0.092),Vector3(0.006,0.002,0.09),trim,true,slider)

# An independent power pack preserves its geometry while the reload hand moves it.
func load_pack(gun: int,trim: Color):
	magazine = Node3D.new()
	pump_grip = Node3D.new()
	add_child(magazine)
	add_child(pump_grip)
	mag_rest = [Vector3(0,-0.177,0.03),Vector3(0,-0.155,-0.208),Vector3(0,-0.144,-0.195),
		Vector3(0,-0.161,-0.176),Vector3(0,-0.136,-0.2),Vector3(0,-0.142,-0.196),
		Vector3(0,-0.165,-0.213),Vector3(0,-0.144,-0.182)][gun]
	magazine.position = mag_rest
	magazine.rotation.x = -0.32 if gun==0 else 0.0
	var dims: Vector3 = [Vector3(0.062,0.163,0.081),Vector3(0.085,0.202,0.108),Vector3(0.123,0.154,0.105),
		Vector3(0.08,0.20,0.085),Vector3(0.074,0.15,0.112),Vector3(0.126,0.155,0.108),
		Vector3(0.192,0.18,0.148),Vector3(0.088,0.17,0.094)][gun]
	var toe := Vector3.DOWN*(dims.y*0.5-0.01)
	shell(Vector3.ZERO,dims.x,dims.y,dims.z,0.01,GRAPHITE,magazine)
	shell(toe,dims.x+0.011,0.026,dims.z+0.01,0.008,BLACK,magazine)
	shell(toe+Vector3.UP*0.016,dims.x+0.004,0.007,dims.z+0.003,0.003,COPPER,magazine)
	for side in [-1.0,1.0]:
		var offset := Vector3(side*dims.x*0.5,0,0)
		shell(offset,0.008,dims.y*0.58,0.042,0.003,INK,magazine)
		for i in 5:
			box(offset+Vector3(0.005*side,(i-2)*dims.y*0.09,0),Vector3(0.002,0.007,0.022),trim,true,magazine)
		box(Vector3(side*dims.x*0.21,0,dims.z*0.5),Vector3(0.01,dims.y*0.67,0.007),BLACK,false,magazine)
		barrel(Vector3(side*dims.x*0.19,dims.y*0.5,0),0.009,dims.z*0.69,COPPER,false,magazine)
	if gun!=0:
		shell(Vector3(0,-0.081,mag_rest.z),dims.x+0.026,0.073,dims.z+0.021,0.013,BLACK)
		shell(Vector3(0,-0.113,mag_rest.z),dims.x+0.03,0.018,dims.z+0.023,0.007,STEEL)

# Keep the finish fixed to each independently moving part. The runtime
# override leaves the editable Blender materials and source GLB untouched.
static var band_finishes := {}

func band_finish(source: StandardMaterial3D) -> StandardMaterial3D:
	if source.resource_name in ["glow","ink","rubber"]:
		return source
	if not band_finishes.has(source):
		var paint := source.duplicate() as StandardMaterial3D
		paint.uv1_triplanar = true
		paint.uv1_scale = Vector3.ONE*5.6
		paint.uv1_triplanar_sharpness = 6
		paint.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS_ANISOTROPIC
		paint.albedo_texture = preload("res://art/armory/patina.webp")
		paint.roughness = 0.93
		paint.roughness_texture = preload("res://art/armory/scuffs.webp")
		paint.roughness_texture_channel = BaseMaterial3D.TEXTURE_CHANNEL_RED
		paint.normal_enabled = true
		paint.normal_texture = preload("res://art/armory/metal_normal.webp")
		paint.normal_scale = 0.52
		band_finishes[source] = paint
	return band_finishes[source]

func bandrunner():
	# Blender exports each finish with its joint prefix and a shared origin.
	# Offset only the magazine to reuse the hand and reload animation pivots.
	magazine = Node3D.new()
	pump_grip = Node3D.new()
	add_child(magazine)
	add_child(pump_grip)
	mag_rest = Vector3(0,-0.155,-0.208)
	magazine.position = mag_rest
	var imported := preload("res://art/armory/bandrunner.glb").instantiate()
	for piece in imported.get_children():
		if not piece is MeshInstance3D:
			continue
		var mount: Node3D = self
		if piece.name.begins_with("Slide_"):
			mount = slider
		elif piece.name.begins_with("Magazine_"):
			mount = magazine
			piece.position -= mag_rest
		piece.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		# The rack and vending preview batch pieces by material override.
		piece.material_override = band_finish(piece.mesh.surface_get_material(0))
		piece.owner = null
		piece.reparent(mount,false)
	imported.free()
	var mark := Label3D.new()
	mark.text = "BAND  32"
	mark.font_size = 64
	mark.pixel_size = 0.00019
	mark.outline_size = 0
	mark.modulate = Color("cfeddf")
	mark.position = Vector3(0,0.013,0.037)
	slider.add_child(mark)
	for i in 6:
		var x := (i-2.5)*0.011
		box(Vector3(x,-0.009,0.037),Vector3(0.009,0.017,0.002),GRAPHITE,false,slider)
		cells.append(box(Vector3(x,-0.009,0.039),Vector3(0.006,0.013,0.002),Plasma.COLORS[1],true,slider))

func hatchjaw(trim: Color,paint: Color):
	# Two parallel accelerator banks, chunky scalloped pump and twin pressure caps.
	barrel(Vector3(0,-0.088,-0.476),0.034,0.49,STEEL)
	shell(Vector3(0,-0.091,-0.43),0.143,0.091,0.191,0.021,INK,pump_grip)
	for k in 7:
		shell(Vector3(0,-0.091,-0.352-k*0.026),0.151,0.1,0.014,0.02,GRAPHITE,pump_grip)
	for s in [-1.0,1.0]:
		var x: float = 0.057*s
		barrel(Vector3(x,0,-0.477),0.053,0.54,GRAPHITE)
		barrel(Vector3(x,0,-0.75),0.057,0.063,BLACK)
		barrel(Vector3(x,0,-0.734),0.059,0.009,COPPER)
		barrel(Vector3(x,0,-0.777),0.059,0.008,trim,true)
		shell(Vector3(x,0,-0.634),0.111,0.13,0.138,0.023,paint)
		for j in 4:
			shell(Vector3(x,0.066,-0.59-j*0.028),0.059,0.007,0.015,0.003,BLACK)
		for j in 7:
			barrel(Vector3(x,0,-0.271-j*0.04),0.055,0.013,COPPER if j%3==0 else BLACK)
		shell(Vector3(x,0,-0.178),0.126,0.139,0.163,0.025,paint)
		shell(Vector3(x,0,-0.107),0.128,0.141,0.019,0.026,STEEL)
		var cap := Vector3(s*0.084,0.007,-0.09)
		for j in 5:
			barrel(cap+Vector3.BACK*0.006*j,0.037-0.006*j,0.008,[BLACK,STEEL,INK,trim,BLACK][j],j==3)
		for j in 3:
			shell(Vector3(0.121*s,0,-0.144-j*0.035),0.007,0.063,0.021,0.003,INK).rotation.x = 0.4
		shell(Vector3(0.042*s,0.066,-0.016),0.032,0.046,0.049,0.008,paint,slider)
		shell(Vector3(0.042*s,0.066,0.009),0.026,0.039,0.006,0.006,BLACK,slider)
		box(Vector3(0.037*s,0.079,0.014),Vector3(0.01,0.005,0.003),trim,true,slider)
	shell(Vector3(0,0.042,-0.49),0.041,0.046,0.46,0.012,STEEL)
	shell(Vector3(0,0.077,-0.675),0.021,0.036,0.028,0.006,BLACK)
	box(Vector3(0,0.088,-0.66),Vector3(0.008,0.009,0.003),trim,true)

# The Chattercoil carries exposed copper windings between two short recoil buffers.
func chattercoil(trim: Color,paint: Color):
	shell(Vector3(0,-0.072,-0.32),0.101,0.093,0.162,0.018,BLACK)
	barrel(Vector3(0,0,-0.285),0.067,0.259,INK)
	for i in 10:
		var z := -0.177-i*0.023
		barrel(Vector3(0,0,z),0.073,0.014,COPPER if i%3 else trim,i%3==0)
		barrel(Vector3(0,0,z-0.008),0.074,0.004,BLACK)
	shell(Vector3(0,0,-0.42),0.16,0.147,0.057,0.04,paint)
	barrel(Vector3(0,0,-0.467),0.058,0.036,BLACK)
	for side in [-1.0,1.0]:
		var x: float = side*0.066
		shell(Vector3(x,0.012,-0.091),0.054,0.095,0.213,0.019,paint,slider)
		shell(Vector3(x,0.008,0.017),0.046,0.078,0.01,0.013,BLACK,slider)
		for j in 4:
			box(Vector3(x,0.029-j*0.013,0.023),Vector3(0.022,0.006,0.003),trim,true,slider)
		barrel(Vector3(x,0.041,-0.29),0.01,0.236,STEEL)
		for k in 6:
			shell(Vector3(side*0.093,0.007,-0.021-0.027*k),0.009,0.046,0.016,0.004,INK,slider).rotation.x = -0.44
		# Shallow, open sight with inward-facing ticks.
		shell(Vector3(side*0.041,0.084,-0.042),0.019,0.061,0.036,0.006,BLACK).rotation.z = -0.31*side
		box(Vector3(side*0.043,0.103,-0.022),Vector3(0.012,0.004,0.003),trim,true)
		shell(Vector3(side*0.042,0.059,-0.314),0.013,0.024,0.224,0.004,paint)
	shell(Vector3(0,0.082,-0.409),0.013,0.03,0.017,0.005,INK)
	box(Vector3(0,0.09,-0.399),Vector3(0.005,0.01,0.004),trim,true)

# Chamfered rings surround a clear sight line. The player aims through the gaps.
func aperture(center: Vector3,radius: float,count: int,depth: float,tint: Color,trim: Color,split:=false):
	var width := 2.0*(radius+0.003)*tan(PI/count)
	for i in count:
		if split and i==0:
			continue
		var angle := i*TAU/count
		var at := center+Vector3(sin(angle),cos(angle),0)*radius
		shell(at,width,0.013,depth,0.003,tint).rotation.z = -angle
		var edge := at+Vector3.BACK*(depth/2+0.002)
		shell(edge,width*0.91,0.009,0.005,0.002,STEEL).rotation.z = -angle
		if i==count/2 or i==1 or i==count-1:
			box(edge+Vector3.BACK*0.004,Vector3(width*0.61,0.003,0.002),trim,true).rotation.z = -angle

func fartrace(trim: Color,paint: Color):
	# Long split acceleration rails and a stepped optical tube with elevation dial.
	shell(Vector3(0,-0.078,-0.403),0.113,0.091,0.209,0.019,INK)
	shell(Vector3(0,0,-0.35),0.137,0.13,0.349,0.024,paint)
	for s in [-1.0,1.0]:
		var x: float = s*0.058
		shell(Vector3(x,0.005,-0.608),0.027,0.089,0.327,0.009,STEEL)
		barrel(Vector3(x,0.042,-0.625),0.007,0.293,trim,true)
		for i in 8:
			box(Vector3(s*0.069,0,-0.22-i*0.036),Vector3(0.006,0.054,0.021),BLACK).rotation.x = 0.4
		shell(Vector3(x,-0.009,-0.068),0.026,0.081,0.151,0.009,paint,slider)
		barrel(Vector3(x,0,0.009),0.009,0.012,BLACK,false,slider)
		barrel(Vector3(x,0,0.016),0.005,0.004,trim,true,slider)
	for i in 4:
		barrel(Vector3(0,0,-0.77-i*0.025),0.065,0.016,BLACK)
	for z in [-0.086,-0.24]:
		shell(Vector3(0,0.075,z),0.066,0.044,0.036,0.008,BLACK)
	aperture(Vector3(0,0.128,-0.159),0.057,16,0.22,BLACK,trim)
	for z in [-0.049,-0.092,-0.241]:
		aperture(Vector3(0,0.128,z),0.066,16,0.026,paint,trim)
	for i in 4:
		barrel(Vector3(0,0.194+i*0.009,-0.163),0.03,0.011,[BLACK,STEEL,trim,INK][i],i==2).rotation.x = 0
		barrel(Vector3(-0.063-i*0.009,0.128,-0.163),0.026,0.011,[BLACK,paint,trim,INK][i],i==2).rotation = Vector3(0,0,PI/2)

func sunmaul(trim: Color,paint: Color):
	# A triangular cluster of three chambers shares a sliding foregrip.
	for i in 3:
		var a := TAU*i/3
		var offset := Vector3(0.087*sin(a),-0.074*cos(a),0)
		barrel(offset+Vector3.FORWARD*0.41,0.057,0.56,BLACK)
		for k in 5:
			barrel(offset+Vector3.FORWARD*(0.544+k*0.034),0.062,0.017,trim if k==3 else STEEL,k==3)
		barrel(offset+Vector3.FORWARD*0.712,0.054,0.041,INK)
		var cap := offset+Vector3.FORWARD*0.107
		for j in 5:
			barrel(cap+Vector3.BACK*j*0.008,0.062-j*0.009,0.01,[paint,BLACK,COPPER,INK,trim][j],j==4)
		for j in 6:
			var angle := j*TAU/6
			barrel(cap+Vector3(cos(angle)*0.043,sin(angle)*0.043,0.017),0.005,0.009,STEEL)
	shell(Vector3(0,-0.112,-0.43),0.151,0.077,0.184,0.018,BLACK,pump_grip)
	for i in 6:
		shell(Vector3(0,-0.113,-0.363-i*0.026),0.158,0.086,0.013,0.018,paint,pump_grip)
	shell(Vector3(0,0.047,-0.32),0.047,0.046,0.45,0.013,STEEL)
	for s in [-1.0,1.0]:
		shell(Vector3(s*0.102,0.021,-0.233),0.098,0.133,0.233,0.024,paint)
		for k in 6:
			shell(Vector3(s*0.104,0.086,-0.155-0.03*k),0.052,0.014,0.015,0.004,BLACK)
		shell(Vector3(s*0.039,0.076,-0.065),0.026,0.053,0.046,0.007,BLACK,slider)
		box(Vector3(s*0.039,0.093,-0.04),Vector3(0.016,0.007,0.005),trim,true,slider)

func gridhammer(trim: Color,paint: Color):
	# Box-fed support weapon with an elevated square sight and protected feed links.
	shell(Vector3(0,-0.006,-0.371),0.193,0.167,0.492,0.027,paint)
	shell(Vector3(0,-0.092,-0.435),0.145,0.123,0.206,0.034,BLACK)
	for i in 8:
		barrel(Vector3(0,0,-0.625-i*0.017),0.081,0.011,trim if i%4==0 else GRAPHITE,i%4==0)
		shell(Vector3(0,0.081,-0.302-i*0.037),0.135,0.015,0.021,0.005,BLACK)
	for s in [-1.0,1.0]:
		shell(Vector3(s*0.075,-0.009,-0.083),0.055,0.133,0.194,0.011,paint,slider)
		shell(Vector3(s*0.075,-0.007,0.015),0.044,0.106,0.01,0.007,INK,slider)
		for k in 4:
			box(Vector3(s*0.075,0.025-0.021*k,0.021),Vector3(0.027,0.009,0.003),trim,true,slider).rotation.z = s*0.37
		shell(Vector3(s*0.059,0.124,-0.115),0.021,0.118,0.086,0.006,GRAPHITE)
		box(Vector3(s*0.055,0.128,-0.07),Vector3(0.009,0.005,0.003),trim,true)
		for j in 5:
			shell(Vector3(s*0.096,-0.022+j*0.027,0),0.015,0.011,0.138,0.004,paint,magazine)
		for j in 7:
			shell(Vector3(s*0.098,0,-0.32-j*0.038),0.018,0.114,0.024,0.008,BLACK)
	shell(Vector3(0,0.182,-0.115),0.132,0.024,0.086,0.008,paint)
	# Guide the exposed feed around the shoulder of the receiver.
	shell(Vector3(-0.115,0.034,-0.238),0.094,0.054,0.082,0.011,GRAPHITE)
	shell(Vector3(-0.116,-0.033,-0.236),0.035,0.158,0.074,0.008,INK).rotation.z = 0.38
	for j in 5:
		var x := -0.103-j*0.012
		var y := -0.092+j*0.03
		barrel(Vector3(x,y,-0.217),0.017,0.107,COPPER)
		barrel(Vector3(x,y,-0.165),0.013,0.009,trim,true)
		barrel(Vector3(x,y,-0.195),0.019,0.026,BLACK)

func null_choir(trim: Color,paint: Color):
	# Ceramic tuning forks flank a suspended luminous core.
	shell(Vector3(0,-0.079,-0.408),0.112,0.086,0.183,0.019,BLACK)
	aperture(Vector3(0,0.128,-0.073),0.062,6,0.035,paint,trim,true)
	for i in 7:
		var z := -0.181-0.06*i
		barrel(Vector3(0,0,z),0.069,0.017,trim,true)
		barrel(Vector3(0,0,z-0.018),0.073,0.019,INK)
	for s in [-1.0,1.0]:
		var x: float = s*0.086
		shell(Vector3(x,0,-0.392),0.041,0.091,0.593,0.016,paint)
		barrel(Vector3(x,0.044,-0.416),0.007,0.524,trim,true)
		for i in 5:
			var at := Vector3(s*(0.074+0.012*i),0.033+0.013*i,-0.12-0.091*i)
			shell(at,0.032,0.15,0.116,0.013,paint).rotation.x = -0.49
			shell(at+Vector3(0,0.01,0.009),0.034,0.119,0.119,0.012,INK).rotation.x = -0.49
			barrel(at+Vector3(0,0.046,0.044),0.009,0.038,trim,true)
			shell(at+Vector3(0,0.055,-0.07),0.024,0.019,0.164,0.007,paint).rotation.x = 0.25
		for i in 3:
			var at := Vector3(s*(0.064+0.012*i),-0.023+i*0.027,-0.021*i)
			barrel(at,0.019,0.153,paint,false,slider)
			barrel(at+Vector3.BACK*0.078,0.013,0.006,INK,false,slider)
			barrel(at+Vector3.BACK*0.082,0.007,0.004,trim,true,slider)
		barrel(Vector3(s*0.041,0,0),0.012,0.09,trim,true,magazine)

# Batch rigid fittings by finish per moving part. Gauge cells need independent visibility.
func merge_hardware(mount: Node3D):
	var groups := {}
	for part in mount.get_children():
		if not part is MeshInstance3D or part in cells:
			continue
		var mat = part.material_override
		if not groups.has(mat):
			groups[mat] = SurfaceTool.new()
			groups[mat].begin(Mesh.PRIMITIVE_TRIANGLES)
		var batch: SurfaceTool = groups[mat]
		var arrays = part.mesh.surface_get_arrays(0)
		var tx: Transform3D = part.transform
		var verts: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
		var normals: PackedVector3Array = arrays[Mesh.ARRAY_NORMAL]
		var order = arrays[Mesh.ARRAY_INDEX]
		for idx in (range(verts.size()) if order==null else order):
			batch.set_normal(tx.basis*normals[idx])
			batch.add_vertex(tx*verts[idx])
		part.free()
	for mat in groups:
		var hardware := MeshInstance3D.new()
		hardware.mesh = groups[mat].commit()
		hardware.material_override = mat
		hardware.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		mount.add_child(hardware)
