extends Node3D

const INFINITE := 0
const MAX_AMMO := 2
const SWORD := 1
const LIFETIME := 25.0
const FRAME := Color("1c2735")
const CORE := Color("f5fbff")
const COLORS := [Color("5affb5"),Color("df88ff"),Color("ffbd56")]

var kind: int
var life := LIFETIME
var rotor := Node3D.new()
var finishes := {}

func build(type: int):
	kind = type
	add_child(rotor)
	if DisplayServer.get_name()=="headless":
		return
	var tint: Color = COLORS[kind]
	var spill := OmniLight3D.new()
	spill.position.y = 0.46
	spill.omni_range = 1.7
	spill.light_color = tint
	spill.light_energy = 1.6
	add_child(spill)
	var halo := TorusMesh.new()
	halo.inner_radius = 0.30
	halo.outer_radius = 0.32
	piece(self,halo,Vector3.UP*0.09,tint)
	if kind==MAX_AMMO:
		# Armoured supply case with corner guards and luminous refill marks.
		block(Vector3.ZERO,Vector3(0.48,0.30,0.30),FRAME)
		for side in [-1,1]:
			block(Vector3(0,side*0.135,0),Vector3(0.50,0.028,0.32),tint)
			block(Vector3(side*0.18,0,0),Vector3(0.044,0.33,0.34),tint)
			block(Vector3(0,0,side*0.16),Vector3(0.16,0.045,0.01),CORE)
			block(Vector3(0,0,side*0.16),Vector3(0.045,0.16,0.01),CORE)
		for i in 3:
			block(Vector3((i-1)*0.075,0.18,0),Vector3(0.05,0.065,0.19),tint)
	elif kind==INFINITE:
		for i in [-1,0,1]:
			var x: float = i*0.115
			var height := 0.29 if i else 0.39
			block(Vector3(x,0,0),Vector3(0.105,height,0.108),FRAME)
			block(Vector3(x,0,0),Vector3(0.058,height-0.09,0.112),tint)
			for side in [-1,1]:
				block(Vector3(x,side*height*0.5,0),Vector3(0.104,0.03,0.105),CORE)
	else:
		var blade := CylinderMesh.new()
		blade.bottom_radius = 0.057
		blade.top_radius = 0.003
		blade.height = 0.51
		blade.radial_segments = 4
		piece(rotor,blade,Vector3.UP*0.10,tint)
		block(Vector3(0,0.04,0),Vector3(0.012,0.38,0.08),CORE)
		block(Vector3(0,-0.16,0),Vector3(0.24,0.04,0.08),tint)
		block(Vector3(0,-0.25,0),Vector3(0.05,0.16,0.06),FRAME)
		block(Vector3(0,-0.34,0),Vector3(0.06,0.04,0.06),CORE)
	var label := Label3D.new()
	label.text = ["INFINITE AMMO","PLASMA SWORD","MAX AMMO"][kind]
	label.modulate = tint
	label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	label.position = Vector3.UP*1.35
	label.pixel_size = 0.003
	label.font_size = 27
	label.outline_size = 8
	label.visibility_range_end = 14.0
	add_child(label)
	animate()

func block(pos: Vector3,size: Vector3,color: Color):
	var box := BoxMesh.new()
	box.size = size
	piece(rotor,box,pos,color)

func piece(parent: Node3D,mesh: Mesh,pos: Vector3,color: Color):
	if not finishes.has(color):
		var mat := StandardMaterial3D.new()
		mat.albedo_color = color
		mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		finishes[color] = mat
	var node := MeshInstance3D.new()
	node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	node.mesh = mesh
	node.position = pos
	node.material_override = finishes[color]
	parent.add_child(node)

func animate():
	rotor.rotation = Vector3(0,life*1.8,0.58 if kind==SWORD else 0.0)
	rotor.position.y = 0.77+sin(life*3.7)*0.085
	rotor.scale = Vector3.ONE*(0.88+0.12*sin(life*12.0) if life<5 else 1.0)
