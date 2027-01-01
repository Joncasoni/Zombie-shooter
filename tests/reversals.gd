extends SceneTree

var failures := 0

func check(ok: bool, label: String):
	if not ok:
		printerr("FAIL ",label)
		failures += 1

func _initialize():
	run.call_deferred()

func run():
	var game = load("res://main.tscn").instantiate()
	root.add_child(game)
	game.begin("solo")
	game.set_physics_process(false)
	for i in 25:
		var z = game.spawn_at(Vector3.ZERO,true)
		var kind := i%5
		z.specialize(kind)
		z.rotation.y = 0.41*i
		var dir: Vector3 = [Vector3.FORWARD,Vector3.BACK,Vector3.RIGHT,Vector3.LEFT,Vector3.ZERO][i/5]
		z.animate(0.02,0)
		var initial: Transform3D = z.model.transform
		game.retire_alien(z,i,z.basis*dir)
		check(z.fall_push.is_equal_approx(dir*z.fall_push.length()),"local impulse")
		if i<10:
			check(z.reverse_fall==((i<5)!=(kind in [1,2])),"alternate direction")
		z.collapse(0.0)
		check(z.model.transform.is_equal_approx(initial),"continuous transition")
		for step in 56:
			z.collapse(1.0/60)
			check(z.model.transform.is_finite() and z.position==Vector3.ZERO,"finite pose and fixed root")
		for foot in z.feet:
			check(foot.global_position.y>0 and foot.global_position.y<0.3,"ankle height %d %f"%[i,foot.global_position.y])
	check(game.traces.size()==20 and game.fallen.size()==12,"horde caps")
	for tween in get_processed_tweens():
		if tween.is_valid():
			tween.custom_step(7.0)
	check(game.traces.is_empty(),"residue fades")
	game.leave()
	game.queue_free()
	await create_timer(0.4).timeout
	print("Reversal failures: ",failures)
	quit(1 if failures else 0)
