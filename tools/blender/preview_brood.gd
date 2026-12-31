extends SceneTree
func _initialize():
	run.call_deferred()
func run():
	var stage := Node3D.new()
	root.add_child(stage)
	var camera := Camera3D.new()
	camera.projection = Camera3D.PROJECTION_ORTHOGONAL
	stage.add_child(camera)
	var env := Environment.new()
	env.background_mode = Environment.BG_COLOR
	env.background_color = Color("0c1925")
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color("bfdbff")
	env.ambient_light_energy = 0.42
	camera.environment = env
	var ground := MeshInstance3D.new()
	ground.mesh=PlaneMesh.new()
	ground.mesh.size=Vector2(70,70)
	var mat := StandardMaterial3D.new()
	mat.albedo_color=Color("13273b")
	mat.metallic_specular=0.0
	mat.albedo_texture=load("res://art/deck.webp")
	mat.uv1_scale=Vector3.ONE*16
	ground.material_override=mat
	stage.add_child(ground)
	for i in 2:
		var light := DirectionalLight3D.new()
		light.rotation_degrees=Vector3(-38,34 if i else -141,0)
		light.light_color=Color("ffeddd") if i else Color("74dfff")
		light.light_energy=1.17 if i else 2.28
		light.shadow_enabled=i==1
		light.directional_shadow_max_distance=16
		stage.add_child(light)
	var rim=OmniLight3D.new()
	stage.add_child(rim)
	rim.position=Vector3(-1,1.7,-1.6)
	rim.omni_range=4.0
	rim.light_energy=4.8
	for i in 10:
		var boss=i<5
		var name9=("boss" if boss else "runner")+str(i%5)
		var doc=GLTFDocument.new()
		var state=GLTFState.new()
		if doc.append_from_file(ProjectSettings.globalize_path("res://tools/blender/previews/"+name9+".glb"),state)!=OK:
			quit(1)
			return
		var rig=doc.generate_scene(state)
		stage.add_child(rig)
		var skin=ShaderMaterial.new()
		skin.shader=load("res://art/creatures/brood.gdshader")
		skin.set_shader_parameter("hide_map",load("res://art/chitin.webp"))
		skin.set_shader_parameter("shell",Color(["514964","763535","22545b","43365b","66533e","245773","874734","2f7669","615478","36504e"][i]))
		skin.set_shader_parameter("tissue",Color(["422a4f","54222b","2c4050","442342","3b2d26","1a3645","552423","1c4c43","341d4f","2d3942"][i]))
		rim.light_color=Color(["ff45aa","ff5628","35ffbf","b067ff","ffb437","2aedff","ff502a","83ffbb","ee68ff","edff3a"][i])
		skin.set_shader_parameter("signal_color",rim.light_color)
		for mesh in rig.find_children("*","MeshInstance3D",true,false):
			mesh.material_override=skin
		rig.rotation.y=PI+[.18,-.35,.12,.27,-.39,.78,-.48,.18,.53,-.30][i]
		var body=rig.get_node("Body")
		var angle=[-.03,-.19,-.16,-.26,-.07,-.38,-.27,-.16,-.20,-.31][i]
		body.rotation.x=angle
		body.position=Vector3.UP*.848-body.basis*(Vector3.UP*.848)
		body.get_node("Skull").rotation.x=-angle*.73
		for s in [-1,1]:
			var side="L" if s<0 else "R"
			body.get_node("Skull/Jaw"+side).rotation.z=s*.22
			body.get_node("Arm"+side).rotation=Vector3(-.31+s*(.13 if boss else .48),.15*s,.16*s)
			body.get_node("Leg"+side).rotation.x=-angle+s*(.11 if boss else .41)
		camera.size=4.15 if boss else 2.99
		camera.position=Vector3(0,2.82,7)
		camera.look_at(Vector3(0,1.34 if boss else 1.01,0))
		await process_frame
		await RenderingServer.frame_post_draw
		root.get_texture().get_image().save_png(ProjectSettings.globalize_path("res://tools/blender/previews/")+name9+".png")
		rig.free()
	quit()
