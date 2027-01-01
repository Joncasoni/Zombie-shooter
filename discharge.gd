extends RefCounted

# Optical profiles follow the order of the eleven ranged stages.
const SHAPE := ["Petal","Fork","Crown","Petal","Lance","Crown","Fork","Vortex","Lance","Vortex","Arc"]
const LENGTH := [0.42,0.68,0.79,0.515,0.88,0.73,0.79,0.71,1.09,0.76,0.62]
const HEIGHT := [0.,0.,0.,0.,0.,0.,0.,0.011,0.036,0.01,0.]
const WIDTH := [0.83,0.84,0.93,0.71,1.05,1.1,1.24,0.79,1.17,1.38,0.86]
const TRAIL := [1.1,1.5,0.92,1.17,2.65,1.3,1.85,2.15,4.9,1.85,2.3]
static var meshes := {}

static func part(parent: Node3D, shape: String, tint: Color) -> MeshInstance3D:
	if meshes.is_empty():
		var source := preload("res://art/discharge.glb").instantiate()
		for child in source.get_children():
			meshes[String(child.name)] = child.mesh
		source.free()
	var node := MeshInstance3D.new()
	node.mesh = meshes[shape]
	node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var mat := ShaderMaterial.new()
	mat.shader = preload("res://shot_energy.gdshader")
	mat.set_shader_parameter("tint",tint)
	node.material_override = mat
	parent.add_child(node)
	return node

static func muzzle(gun: int) -> Vector3:
	return Vector3(0,HEIGHT[gun],-LENGTH[gun])
