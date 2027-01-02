extends RefCounted

const Armory = preload("res://armory.gd")
const KITS = preload("res://art/armory/evolutions.glb")
const EFFECTS := [
	"Explosive plasma rounds",
	"Chain lightning hits up to 3 more aliens",
	"Pellets ignite aliens",
	"Hold the trigger to fire faster",
	"Shots pierce up to 4 aliens",
	"Kills trigger chain explosions",
	"Every 15th shot releases a stunning shockwave",
	"Every 25th shot creates a black hole"
]

# Attach to the receiver so the kit tracks recoil and reload poses, while
# the bolt, magazine and pump continue to cycle underneath independently.
static func mount(weapon: Armory, gun: int) -> StandardMaterial3D:
	var library := KITS.instantiate()
	var kit := library.get_node("Evolution%d"%gun) as MeshInstance3D
	kit.owner = null
	kit.reparent(weapon,false)
	library.free()
	kit.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var glow: StandardMaterial3D
	for i in kit.mesh.get_surface_count():
		var mat := kit.mesh.surface_get_material(i) as StandardMaterial3D
		if mat.resource_name=="glow":
			glow = mat.duplicate()
			glow.albedo_color = Armory.Plasma.COLORS[gun]
			glow.emission_enabled = true
			glow.emission = glow.albedo_color
			kit.set_surface_override_material(i,glow)
		else:
			kit.set_surface_override_material(i,Armory.surface_finish(mat))
	return glow
