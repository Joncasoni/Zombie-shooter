extends SceneTree
# Fixed 60 Hz, one Easy bot already facing the player on the Watch Floor.
const DT := 1.0/60.0

func _initialize():
	run.call_deferred()

func run():
	var g = load("res://main.tscn").instantiate()
	root.add_child(g)
	g.begin("solo","",true,0)
	g.set_physics_process(false)
	g.countdown = 0
	for id in [3,4]:
		g.bots.erase(id)
		g.remove_player(id)
	await physics_frame
	var p = g.players[1]
	var b = g.players[2]
	var close_wins := 0
	for gap in [3.0,7.0]:
		var wins := 0
		for gun in g.Actor.SWORD:
			for bolt in g.bolts.get_children():
				bolt.queue_free()
			g.arena_spawn(p)
			g.arena_spawn(b)
			g.equip_stage(b,gun)
			p.position = Vector3(0,0.04,gap*0.5)
			b.position = Vector3(0,0.04,-gap*0.5)
			b.rotation.y = PI
			b.pitch = 0
			g.bots[2] = g.ArenaBot.new(0)
			seed(2026+gun)
			await physics_frame
			var next_swing := 0
			for tick in 240:
				g.advance_bolts(DT)
				if p.dead or b.dead:
					break
				var distance: float = p.position.distance_to(b.position)
				p.move = Vector2.UP if distance>1.15 else Vector2.ZERO
				p.buttons = g.SPRINT
				if distance<1.65 and tick>=next_swing:
					p.buttons |= g.Actor.KNIFE
					next_swing = tick+40
				g.simulate(DT)
				await physics_frame
			if b.dead and not p.dead:
				wins += 1
			print(gap," m ",g.Actor.WEAPONS[gun][0]," HP ",p.hp," / ",b.hp)
		print("Knife wins at ",gap," m: ",wins,"/11")
		if gap==3.0:
			close_wins = wins
		elif close_wins<5 or wins>=close_wins:
			printerr("Expected several viable close matchups and fewer wins from range")
			quit(1)
			return
	g.leave()
	g.queue_free()
	await create_timer(0.5).timeout
	quit()
