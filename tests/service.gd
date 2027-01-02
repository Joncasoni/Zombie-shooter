extends SceneTree

const Armory = preload("res://armory.gd")
const Finish = preload("res://service.gdshader")
var failures := 0

func check(condition: bool, message: String):
	if not condition:
		printerr("FAIL ",message)
		failures += 1

func _initialize():
	run.call_deferred()

func inspect(mesh: ArrayMesh, groups: Dictionary):
	for surface in mesh.get_surface_count():
		var mat := mesh.surface_get_material(surface)
		if mat is ShaderMaterial and mat.shader==Finish:
			check(mat.get_shader_parameter("rack")==true,"world UV orientation")
			var arrays := mesh.surface_get_arrays(surface)
			for uv in arrays[Mesh.ARRAY_TEX_UV]:
				groups[floori(uv.x*16)] = true

func run():
	var scene = load("res://tests/preview_service.tscn").instantiate()
	root.add_child(scene)
	scene.set_physics_process(false)
	var station = scene.game.station
	var kit = station.kit
	var door: ArrayMesh = kit.geometry(kit.BULKHEAD,"Frame")
	var kinds := {}
	for uv in door.surface_get_arrays(0)[Mesh.ARRAY_TEX_UV]:
		kinds[floori(uv.x*16)] = true
	check(kinds.has_all([0,2,4,5,6,8,10,11,14]),"door seals, metal, paint, bevels and lamps")
	check(kit.door_finish.get_shader_parameter("bulkhead"),"shared door finish")
	for shot in 4:
		scene.shot = shot
		scene.show_view()
		scene.advance(1.7)
		if shot<2:
			var groups := {}
			inspect(station.outfitter.model(shot),groups)
			check(groups.has_all([0,2,4,5,6,14]),"rack and multiplayer material masks")
			check(groups.has(11 if shot==0 else 13),"exposed ceramic or painted edge")
			var slide = scene.game.view.weapon.slider.get_node("Slide_steel")
			check(slide.material_override.shader==Finish and not slide.material_override.get_shader_parameter("rack"),"independent first-person projection")
		check(scene.game.view.weapon.visible==(shot<2),"inspection framing")
		await process_frame
	var other = Armory.new()
	other.build(2,0)
	check(other.find_children("*","MeshInstance3D",true,false)[0].material_override is StandardMaterial3D,"other weapon finish")
	other.free()
	scene.game.leave()
	scene.queue_free()
	await create_timer(.4).timeout
	print("Service failures: ",failures)
	quit(1 if failures else 0)
