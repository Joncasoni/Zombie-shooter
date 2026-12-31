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
	check(s.kit.meshes.size()==7,"one mesh per moving assembly")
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
