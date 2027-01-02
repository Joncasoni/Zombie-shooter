extends RefCounted

const GUIDE = preload("res://art/armory/guide.glb")
const TRANSOM = preload("res://art/armory/transom.glb")
const BULKHEAD = preload("res://art/armory/bulkhead.glb")
const INTAKE = preload("res://art/armory/intake.glb")
const TRACKER = preload("res://art/armory/orrery.glb")
const FIXTURE = preload("res://art/armory/luminaire.glb")

# Batch each rigid joint just once, keeping its Blender finish in vertex
# colors and its emission mask in UV. Repeated instances share the geometry.
var meshes := {}
var paints := {}
var door_finish: ShaderMaterial

func geometry(scene: PackedScene, joint: String) -> ArrayMesh:
	var key := scene.resource_path+joint
	if meshes.has(key):
		return meshes[key]
	var source := scene.instantiate()
	var vertices := PackedVector3Array()
	var normals := PackedVector3Array()
	var indices := PackedInt32Array()
	var colors := PackedColorArray()
	var masks := PackedVector2Array()
	for piece in source.get_children():
		if not piece is MeshInstance3D or not piece.name.begins_with(joint+"_"):
			continue
		var surface = piece.mesh.surface_get_arrays(0)
		var finish: StandardMaterial3D = piece.mesh.surface_get_material(0)
		var offset := vertices.size()
		var tint := finish.albedo_color.srgb_to_linear()
		var lit := piece.name.begins_with(joint+"_glow")
		var pilot := piece.name.begins_with(joint+"_lamp")
		var mask := Vector2(float(lit),float(pilot))
		var pos: PackedVector3Array = surface[Mesh.ARRAY_VERTEX]
		var normal: PackedVector3Array = surface[Mesh.ARRAY_NORMAL]
		vertices.append_array(piece.transform*pos)
		normals.append_array(Transform3D(piece.basis,Vector3.ZERO)*normal)
		var finish_uv = surface[Mesh.ARRAY_TEX_UV]
		for i in pos.size():
			colors.append(tint)
			masks.append(finish_uv[i] if scene==BULKHEAD else mask)
		if surface[Mesh.ARRAY_INDEX]==null:
			for i in pos.size(): indices.append(offset+i)
		else:
			for i in surface[Mesh.ARRAY_INDEX]: indices.append(offset+i)
	source.free()
	var arrays := []
	arrays.resize(Mesh.ARRAY_MAX)
	arrays[Mesh.ARRAY_VERTEX] = vertices
	arrays[Mesh.ARRAY_NORMAL] = normals
	arrays[Mesh.ARRAY_INDEX] = indices
	arrays[Mesh.ARRAY_COLOR] = colors
	arrays[Mesh.ARRAY_TEX_UV] = masks
	var mesh := ArrayMesh.new()
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,arrays)
	meshes[key] = mesh
	return mesh

func mount(parent: Node3D, scene: PackedScene, at: Vector3, tint: Color, joint:="Frame") -> MeshInstance3D:
	var part := MeshInstance3D.new()
	part.mesh = geometry(scene,joint)
	if not paints.has(tint):
		var mat := ShaderMaterial.new()
		mat.shader = preload("res://station_kit.gdshader")
		mat.set_shader_parameter("light_color",tint)
		mat.set_shader_parameter("wear_map",preload("res://art/armory/scuffs.webp"))
		paints[tint] = mat
	if scene==BULKHEAD:
		if not door_finish:
			door_finish = preload("res://service.gd").finish(tint,true)
		part.material_override = door_finish
	else:
		part.material_override = paints[tint]
	part.position = at
	part.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	parent.add_child(part)
	return part
