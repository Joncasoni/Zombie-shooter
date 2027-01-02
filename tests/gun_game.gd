extends SceneTree

func _initialize():
	run.call_deferred()

func run():
	seed(2345)
	var game = load("res://main.tscn").instantiate()
	root.add_child(game)
	await physics_frame
	await physics_frame
	for level in 3:
		game.view.arena_button.pressed.emit()
		assert(game.view.arena_panel.visible)
		game.view.arena_panel.get_child(2+level).pressed.emit()
		assert(game.bots.size()==3 and game.bots[2].skill==level)
		assert(game.station.opened==127 and not game.station.wall_displays[0].visible)
		assert(game.players[1].weapon==0)
		for a in game.players.values():
			for b in game.players.values():
				assert(a==b or a.position.distance_to(b.position)>28)
		for i in 28800:
			if i%3600==0:
				print("Time ",i/60," stages ",game.players.values().map(func(p):return p.weapon+1))
			await physics_frame
			if game.finished:
				break
		print("level ",level," finished ",game.finished)
		assert(game.finished and game.final_scores[0][6]==12)
		assert(game.infected.is_empty() and game.wave==0)
		assert(game.players.values().any(func(p):return p.kills>0))
		game.leave()
		await physics_frame
	game.begin("solo")
	assert(game.bots.is_empty() and game.wave==1 and game.station.opened==0 and game.station.wall_displays[0].visible)
	game.leave()
	game.queue_free()
	await create_timer(0.5).timeout
	quit()
