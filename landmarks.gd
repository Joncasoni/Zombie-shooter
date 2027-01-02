extends Node3D
const CRADLE = preload("res://art/armory/cradle.glb")
const COIL = preload("res://art/armory/inductor.glb")
const SEAL = preload("res://art/armory/seal.glb")
var finish := ShaderMaterial.new()

func mount(scene: PackedScene, at: Vector3, yaw: float):
	var rig := scene.instantiate() as Node3D
	add_child(rig)
	rig.position = at
	rig.rotation.y = yaw
	var part := rig.get_child(0) as MeshInstance3D
	part.material_override = finish
	part.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	part.visibility_range_end = 42

func build(station):
	name = "Landmarks"
	station.add_child(self)
	finish.shader = preload("res://landmarks.gdshader")
	finish.set_shader_parameter("grit",preload("res://art/hull.webp"))
	station.lighting.grid.append(func(on: bool): finish.set_shader_parameter("live",on))
	for side in [-1,1]:
		for x in [-26,-18]:
			mount(CRADLE,Vector3(x,2.81,side*4),PI if side>0 else 0.0)
		# Feet stay inside the transformer footprints. The switch remains framed.
		mount(COIL,Vector3(0,0,14+side*1.64),0.0)
		mount(SEAL,Vector3(22,0,20+side*.54),0.0 if side>0 else PI)
		mount(SEAL,Vector3(8+side*.54,0,28),side*PI/2)
