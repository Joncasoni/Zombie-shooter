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

func show_charge(fraction: float,kick: float):
	slider.position.z = 0.036*kick
	for i in cells.size():
		cells[i].visible = i < ceilf(6*fraction)

# Keep the finish fixed to each independently moving part. The runtime
# override leaves the editable Blender materials and source GLB untouched.
static var finishes := {}
static var service_finishes := {}

static func service_finish(source: StandardMaterial3D) -> Material:
	if not service_finishes.has(source):
		service_finishes[source] = preload("res://service.gd").finish(source.albedo_color)
	return service_finishes[source]


static func surface_finish(source: StandardMaterial3D) -> StandardMaterial3D:
	if source.resource_name in ["glow","ink","rubber"]:
		return source
	if not finishes.has(source):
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
		finishes[source] = paint
	return finishes[source]

const MODELS = [
	preload("res://art/armory/pip9.glb"), preload("res://art/armory/bandrunner.glb"),
	preload("res://art/armory/hatchjaw.glb"), preload("res://art/armory/chattercoil.glb"),
	preload("res://art/armory/fartrace.glb"), preload("res://art/armory/sunmaul.glb"),
	preload("res://art/armory/gridhammer.glb"), preload("res://art/armory/null_choir.glb"),
	preload("res://art/armory/longwatch.glb"), preload("res://art/armory/starfall.glb"),
	preload("res://art/armory/arcstring.glb")
]
const MARKS = ["PIP 09","BAND  32","HJ  /  8","CC  42","FT   14","SM  12","GH  72","NC  40","LW   03","SF   01"]

func build(gun: int, _tier: int):
	add_child(slider)
	# Blender exports each finish with its joint prefix and a shared origin.
	# Offset only the magazine to reuse the hand and reload animation pivots.
	magazine = Node3D.new()
	pump_grip = Node3D.new()
	add_child(magazine)
	add_child(pump_grip)
	mag_rest = [Vector3(0,-0.177,0.03),Vector3(0,-0.155,-0.208),Vector3(0,-0.144,-0.195),
		Vector3(0,-0.161,-0.176),Vector3(0,-0.136,-0.2),Vector3(0,-0.142,-0.196),
		Vector3(0,-0.165,-0.213),Vector3(0,-0.144,-0.182),
		Vector3(0,-0.145,-0.20),Vector3(0,-0.15,-0.21),Vector3.ZERO][gun]
	magazine.position = mag_rest
	magazine.rotation.x = -0.32 if gun==0 else 0.0
	var imported: Node3D = MODELS[gun].instantiate()
	for piece in imported.get_children():
		if not piece is MeshInstance3D:
			continue
		var mount: Node3D = self
		if piece.name.begins_with("Slide_"):
			mount = slider
		elif piece.name.begins_with("Magazine_"):
			mount = magazine
			piece.transform = magazine.transform.affine_inverse()*piece.transform
		elif piece.name.begins_with("Pump_"):
			mount = pump_grip
		piece.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		# The rack and vending preview batch pieces by material override.
		var source := piece.mesh.surface_get_material(0) as StandardMaterial3D
		piece.material_override = service_finish(source) if gun in [0,1] else surface_finish(source)
		piece.owner = null
		piece.reparent(mount,false)
	imported.free()
	if gun==Plasma.Actor.BOW:
		return
	var mark := Label3D.new()
	mark.text = MARKS[gun]
	mark.font_size = 64
	mark.pixel_size = 0.00019
	mark.outline_size = 0
	mark.modulate = Color("cfeddf")
	mark.position = Vector3(0,0.013,0.037)
	slider.add_child(mark)
	for i in 6:
		var x := (i-2.5)*0.011
		box(Vector3(x,-0.009,0.037),Vector3(0.009,0.017,0.002),GRAPHITE,false,slider)
		cells.append(box(Vector3(x,-0.009,0.039),Vector3(0.006,0.013,0.002),Plasma.COLORS[gun],true,slider))

