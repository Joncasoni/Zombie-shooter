extends SceneTree

const Plasma = preload("res://plasma.gd")
var failures := 0

func check(ok: bool, label: String):
	if not ok:
		printerr("FAIL ",label)
		failures += 1

func _initialize():
	run.call_deferred()

func run():
	for i in 8:
		var start: float = [12,15,6,10,30,8,22,20][i]
		var floor_damage: float = [0.65,0.6,0.3,0.45,0.85,0.4,0.75,0.7][i]
		for distance in [0.0,start*0.7,start]:
			check(Plasma.range_factor(i,distance)==1.0,"close range %d"%i)
		check(is_equal_approx(Plasma.range_factor(i,start*1.5),(1+floor_damage)/2),"midpoint %d"%i)
		for distance in [start*2,65.0]:
			check(is_equal_approx(Plasma.range_factor(i,distance),floor_damage),"floor %d"%i)
	for i in range(8,12):
		check(Plasma.range_factor(i,65.0)==1.0,"exempt stage %d"%i)
	var game = load("res://main.tscn").instantiate()
	root.add_child(game)
	game.begin("solo")
	game.set_physics_process(false)
	game.countdown = 0
	game.wave = 2
	var player = game.players[1]
	player.position = Vector3(0,50,0)
	for arena in [false,true]:
		game.gun_game = arena
		var victim = game.spawn_at(Vector3(0,50,-18.34),not arena)
		await physics_frame
		for height in [1.0,1.6]:
			for dt in [0.016,0.15]:
				victim.hp = 1000
				var start: Vector3 = player.position+Vector3.UP*height
				game.launch_bolts(player,start,PackedVector3Array([Vector3.FORWARD]),Vector3.FORWARD*0.52,0,42*1.3)
				for frame in 40:
					game.advance_bolts(dt)
				var expected := roundi(42*1.3*0.825*(2.2 if height>1.54 else 1.0))
				check(victim.hp==1000-expected,"mode %s height %s dt %s hp %s"%[arena,height,dt,victim.hp])
				for bolt in game.bolts.get_children(): bolt.free()
		victim.free()
	game.gun_game = false
	game.leave()
	game.queue_free()
	await create_timer(0.5).timeout
	print("Range failures: ",failures)
	quit(1 if failures else 0)
