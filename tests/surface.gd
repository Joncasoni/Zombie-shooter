extends SceneTree

var failures := 0

func check(ok: bool, message: String):
	if not ok:
		printerr("FAIL "+message)
		failures += 1

func _initialize():
	run.call_deferred()

func run():
	var game = load("res://main.tscn").instantiate()
	root.add_child(game)
	game.begin("solo")
	game.set_physics_process(false)
	var p = game.players[1]
	var s = game.station
	check(not s.can_unlock(5) and not s.can_unlock(6),"locked prerequisites")
	for wing in [2,8]:
		s.set_doors(wing)
		check(s.can_unlock(5)==(wing==2) and s.can_unlock(6)==(wing==8),"wing unlocks its entrance")
	s.set_doors(127)
	s.advance(1.5)
	var nav = game.get_world_3d().navigation_map
	for frame in 120:
		await physics_frame
		if frame>3 and NavigationServer3D.map_get_closest_point(nav,Vector3(21,0,28)).distance_to(Vector3(21,0,28))<0.5: break
	for i in 2:
		var heading := Vector3.BACK if i==0 else Vector3.RIGHT
		var start: Vector3 = s.EXITS[i]-heading+Vector3.UP*0.05
		p.suited = false
		p.position = start
		check(p.test_move(p.global_transform,heading*2),"barrier without suit %d"%i)
		p.position = s.LOCKERS[i]-heading*1.5
		p.buttons = game.USE
		game.handle_gun(p,0.016)
		check(p.suited,"locker %d"%i)
		p.position = start
		check(not p.test_move(p.global_transform,heading*2),"cross with suit %d"%i)
		var path = NavigationServer3D.map_get_path(nav,s.GATES[5+i]-Vector3.BACK,Vector3(21,0,28),true)
		check(path.size()>1 and path[-1].distance_to(Vector3(21,0,28))<0.5,"nav to deck %d"%i)
	p.position = Vector3(21,0.05,33)
	check(p.test_move(p.global_transform,Vector3.BACK*2),"guardrail")
	p.position = Vector3(31,0.05,0)
	check(p.test_move(p.global_transform,Vector3.RIGHT*2),"window collision")
	s.set_doors(0)
	await create_timer(0.25).timeout
	game.leave()
	game.queue_free()
	await create_timer(0.25).timeout
	print("Surface failures: ",failures)
	quit(1 if failures else 0)
