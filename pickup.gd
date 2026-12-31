extends Node3D

const INFINITE := 0
const MAX_AMMO := 2
const SWORD := 1
const LIFETIME := 25.0
const MODEL = preload("res://art/armory/drops.glb")
const JOINTS := ["Frame","Slide","Magazine"]
static var kit := preload("res://station_kit.gd").new()
const COLORS := [Color("5affb5"),Color("df88ff"),Color("ffbd56")]
# Saturated lens finishes keep the glow colored under the Watch Floor lights.
const LENSES := [Color("119b61"),Color("9825c5"),Color("cb7314")]

var kind: int
var life := LIFETIME
var rotor := Node3D.new()
var marker: MeshInstance3D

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
	marker = kit.mount(self,MODEL,Vector3.UP*0.06,LENSES[kind],"Pump")
	kit.mount(rotor,MODEL,Vector3.ZERO,LENSES[kind],JOINTS[kind])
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

func animate():
	if marker:
		marker.rotation.y = life*0.35
		marker.scale = Vector3.ONE*(0.93+0.07*sin(life*12.0) if life<5 else 1.0)
	rotor.rotation = Vector3(0,life*1.8,0.58 if kind==SWORD else 0.0)
	rotor.position.y = 0.77+sin(life*3.7)*0.085
	rotor.scale = Vector3.ONE*(0.88+0.12*sin(life*12.0) if life<5 else 1.0)
