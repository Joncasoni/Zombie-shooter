extends SceneTree

var failures := 0

func check(ok: bool, label: String):
	if not ok:
		failures += 1
		printerr("FAIL ",label)

func _initialize():
	run.call_deferred()

func run():
	var game = load("res://main.tscn").instantiate()
	root.add_child(game)
	var f = game.feedback
	var menu = f.menu_music
	var level = f.map_music
	check(menu.playing and not level.playing,"title screen")
	check(menu.stream.loop and level.stream.loop,"looping imports")
	game.set_music_volume(0.25)
	game.begin("solo")
	f._process(0.625)
	check(menu.playing and level.playing and is_equal_approx(level.volume_linear,0.0625),"midpoint")
	game.set_music_volume(0)
	check(menu.volume_linear==0 and level.volume_linear==0,"mute both")
	game.set_music_volume(0.25)
	f._process(0.625)
	check(level.playing and not menu.playing and is_equal_approx(level.volume_linear,0.125),"map")
	game.view.menu("Paused")
	check(f.in_map and level.playing and not menu.playing,"pause")
	game.view.enter()
	game.leave()
	f._process(0.3)
	game.begin("host")
	f._process(1.3)
	check(game.waiting and level.playing and not menu.playing,"reverse fade into lobby")
	game.leave()
	f._process(1.3)
	check(menu.playing and not level.playing,"return to menu")
	game.queue_free()
	await create_timer(0.25).timeout
	print("Music failures: ",failures)
	quit(1 if failures else 0)
