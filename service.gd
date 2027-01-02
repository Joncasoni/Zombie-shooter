extends RefCounted

static func finish(tint: Color, door := false) -> ShaderMaterial:
	var material := ShaderMaterial.new()
	material.shader = preload("res://service.gdshader")
	material.set_shader_parameter("paint",tint)
	material.set_shader_parameter("bulkhead",door)
	material.set_shader_parameter("patina",preload("res://art/armory/patina.webp"))
	material.set_shader_parameter("abrasion",preload("res://art/armory/scuffs.webp"))
	return material
