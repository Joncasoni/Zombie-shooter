extends SceneTree

var failures := 0

func check(ok: bool, reason: String):
	if not ok:
		printerr("FAIL ",reason)
		failures += 1

func _initialize():
	run.call_deferred()

func run():
	var game = load("res://main.tscn").instantiate()
	root.add_child(game)
	game.begin("solo")
	game.set_physics_process(false)
	var s = game.station
	check(s.kit.meshes.size()==11,"one mesh per moving assembly")
	var size: Vector3 = s.lighting.profile.get_aabb().size
	check(Vector2(size.x,size.y).is_equal_approx(Vector2(2,1)),"light scatter dimensions")
	var landmarks = s.get_node("Landmarks")
	check(landmarks.get_child_count()==10,"four cradles, two coils and four seal faces")
	check(landmarks.find_children("*","CollisionObject3D",true,false).is_empty(),"visuals leave paths intact")
	var seals := 0
	for rig in landmarks.get_children():
		var piece = rig.get_child(0)
		check(piece.mesh.get_surface_count()==1 and piece.material_override==landmarks.finish,"single shared finish")
		check(piece.cast_shadow==GeometryInstance3D.SHADOW_CASTING_SETTING_OFF,"shadow budget")
		if rig.scene_file_path=="res://art/armory/seal.glb":
			seals += 1
			var origin: Vector3 = s.EXITS[0] if rig.position.x>15 else s.EXITS[1]
			var normal: Vector3 = rig.basis.z
			var offset: Vector3 = rig.position-origin
			check(offset.is_equal_approx(normal*.54),"seal faces out of bulkhead")
			var bounds: AABB = piece.get_aabb()
			check(bounds.position.y<=.003,"seal rests on deck")
			check(bounds.position.z+offset.length()<.23,"mount reaches wall")
	check(seals==4,"interior and exterior collars")
	var lamps := []
	for node in s.get_children():
		if node is OmniLight3D and node.light_color == s.lighting.EMERGENCY:
			lamps.append(node)
	check(lamps.size() >= 2,"emergency lighting")
	var count: int = s.get_child_count()
	for on in [true,true,false]:
		s.set_power(on)
		check(landmarks.finish.get_shader_parameter("live")==on,"inductor responds to breaker")
		for lamp in lamps:
			check((lamp.light_color != s.lighting.EMERGENCY) == on,"grid lamp color")
		check(s.get_child_count() == count,"reuse fixtures across grid changes")
	var rig = s.lighting
	check(rig.keys.size()==16 and rig.washes.size()==14,"all indoor banks and vents")
	check(rig.keys.filter(func(lamp): return lamp.shadow_enabled).size()==10,"shadow budget")
	for lamp in rig.keys:
		check(lamp.distance_fade_enabled,"bounded key shadows")
		check(lamp.get_child(0).material_override.get_shader_parameter("hue")==lamp.light_color,"beam follows key")
	for lamp in rig.washes:
		check(not lamp.shadow_enabled and lamp.distance_fade_enabled,"vent cost")
	var enemy = game.spawn_at(Vector3(0,0.1,14),true)
	enemy.animate(0.1,0)
	check(enemy.contact.visible and is_equal_approx(enemy.contact.global_position.y,0.014),"floor contact")
	enemy.position = Vector3(0,4.1,-20)
	enemy.animate(0.1,0)
	check(enemy.contact.visible and is_equal_approx(enemy.contact.global_position.y,4.014),"upper deck contact")
	enemy.position = Vector3(10.5,0.1,-9.15)
	enemy.animate(0.1,0)
	check(not enemy.contact.visible,"no ramp projection")
	enemy.free()
	check(rig.motes.size()==6,"bounded dust fields")
	for field in rig.motes:
		check(field.multimesh.mesh==rig.profile,"shared particle profile")
	check(rig.charge==0 and rig.rotor.rotation.z==0,"idle alternator")
	s.set_power(true)
	rig.advance(0.75)
	check(rig.charge>0 and rig.charge<1,"gradual startup")
	check(rig.rotor.rotation.z*rig.copper.rotation.z<0,"counter rotation")
	s.set_power(true)
	check(rig.elapsed==0.75,"repeated network state preserves pulse")
	rig.advance(1.0)
	check(rig.charge==1 and rig.current.get_shader_parameter("elapsed")>1.0,"live conduits")
	s.set_power(false)
	rig.advance(1.5)
	var stopped: Basis = rig.rotor.basis
	rig.advance(0.5)
	check(stopped.is_equal_approx(rig.rotor.basis) and rig.elapsed==0,"reset after shutdown")
	for mesh in s.kit.meshes.values():
		check(mesh.get_surface_count()==1 and mesh.get_aabb().has_volume(),"batched 3D geometry")
	for i in s.VENTS.size():
		check(s.blades[i].mesh==s.blades[0].mesh,"shared impeller")
		var initial: float = s.blades[i].rotation.z
		game.seals[i]=1
		game.pressure[i]=0.5
		s.show_vents(game.seals,game.pressure,0.1)
		check(s.blades[i].rotation.z!=initial and s.alarms[i].visible,"breach indicator")
		for j in 3:
			check(s.shutters[i][j].visible==(j==0),"separate repair plates")
	s.set_doors(1)
	for gate in s.gates:
		var right = gate[0][1]
		check(right[5].text==right[6].text and "1000" in right[6].text,"price on both faces")
	s.advance(0.6)
	check(s.gates[0][0][0][1].collision_layer==1,"opening door collision")
	s.set_doors(127)
	s.advance(1.5)
	for gate in s.gates:
		for leaf in gate[0]:
			check(not leaf[0].visible and leaf[1].collision_layer==0,"door fully open")
	s.set_doors(0)
	for gate in s.gates:
		for leaf in gate[0]:
			check(leaf[0].visible and leaf[1].collision_layer==1,"door reset")
	await create_timer(0.4).timeout
	game.leave()
	game.queue_free()
	await create_timer(0.25).timeout
	print("Architecture failures: ",failures)
	quit(1 if failures else 0)
