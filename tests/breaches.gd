extends SceneTree

var failures := 0

func check(ok: bool, label: String):
	if not ok:
		printerr("FAIL ",label)
		failures += 1

func _initialize():
	run.call_deferred()

func run():
	var scene = preload("res://tests/preview_breaches.tscn").instantiate()
	root.add_child(scene)
	scene.set_physics_process(false)
	var game = scene.game
	var station = game.station
	for i in station.VENTS.size():
		game.seals[i] = 1
		game.pressure[i] = 0.07
	station.show_vents(game.seals,game.pressure,0.016)
	for i in station.VENTS.size():
		check(station.slides[i].visible and station.shutters[i][0].visible,"sealed return %d"%i)
	game.seals.fill(0)
	station.show_vents(game.seals,game.pressure,0.016)
	for slide in station.slides:
		check(not slide.visible,"fan clear before release")
	game.pressure.fill(0)
	station.show_vents(game.seals,game.pressure,1.0)
	for slide in station.slides:
		check(slide.visible and is_equal_approx(slide.position.y,1.11),"fan reseated")
	for kind in 5:
		scene.kind = kind
		scene.reset_vent()
		for f in 40:
			scene.advance(1.0/60)
		check(game.infected.is_empty(),"no early spawn")
		scene.advance(1.0/60)
		var z = game.infected[game.serial]
		check(z.species==kind and z.entry_vent==0,"species exit %d"%kind)
		var origin: Vector3 = z.position
		var start: Vector3 = z.model.position
		var hp: int = z.hp
		for f in 50:
			z.animate(1.0/60,0)
			check(z.model.transform.is_finite() and z.skull.global_transform.is_finite(),"finite pose")
			check(z.position==origin and z.hp==hp and z.collision_layer==4,"live collision")
		check(z.entry_vent==-1 and z.model.position.distance_to(start)>0.25,"blend into chase")
		game.start_entry(z,0,0.0)
		z.hp -= 1
		z.animate(0.016,0)
		check(z.entry_vent==-1,"hit interrupts entry")
		await process_frame
	game.leave()
	scene.queue_free()
	await create_timer(0.4).timeout
	print("Breach failures: ",failures)
	quit(1 if failures else 0)
