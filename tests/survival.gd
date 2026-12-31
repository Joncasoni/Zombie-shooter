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
	await physics_frame
	var p = game.players[1]
	p.position = Vector3(0,0.04,2)
	p.rotation.y = 0
	var rear = game.feedback.alien_step_db(p,p.position+Vector3.BACK)
	var front = game.feedback.alien_step_db(p,p.position+Vector3.FORWARD)
	check(rear-front==4.0,"rear steps stand out")
	p.rotation.y = PI
	check(game.feedback.alien_step_db(p,p.position+Vector3.BACK)==front,"turning updates level")
	p.rotation.y = 0
	var z = game.spawn_at(p.position+Vector3.FORWARD,true)
	game.infected[99] = z
	for round_id in [1,2,3,4]:
		game.wave = round_id
		p.hp = 100
		z.cooldown = 0
		game.chase(z,[p],0.016)
		if round_id<=3:
			game.chase(z,[p],game.EARLY_WINDUP[round_id-1]-0.01)
			check(p.hp==100,"windup before contact")
			game.chase(z,[p],0.02)
		check(p.hp==66,"single strike")
	game.wave = 1
	p.hp = 100
	z.hp = 120
	z.cooldown = 0
	game.chase(z,[p],0.016)
	game.chase(z,[p],0.23)
	p.buttons = p.KNIFE
	for i in 15:
		game.handle_gun(p,0.016)
		p.buttons = 0
		if game.infected.has(99):
			game.chase(z,[p],0.016)
	check(p.kills==1 and p.hp==100,"round one knife lands before damage")
	game.add_player(2,"Two")
	game.add_player(3,"Three")
	var view = game.view
	p.down(45)
	p.move = Vector2.RIGHT
	p.buttons = p.JUMP|game.SPRINT|p.CROUCH
	p.walk(0.016)
	check(p.velocity.x>0 and p.velocity.x<1.1 and p.velocity.y<=0 and not p.sprinting and p.slide_left==0,"crawl only")
	check(view.perspective(p)==p,"bleeding player stays in control")
	p.bleed_out()
	p.walk(0.016)
	check(p.velocity.x==0 and view.perspective(p)==game.players[2],"spectate on death")
	var key := InputEventKey.new()
	key.keycode = KEY_Q
	key.pressed = true
	Input.parse_input_event(key)
	Input.flush_buffered_events()
	await physics_frame
	check(view.perspective(p)==game.players[3] and view.perspective(p)==game.players[3],"one cycle per press")
	key = key.duplicate()
	key.pressed = false
	Input.parse_input_event(key)
	Input.flush_buffered_events()
	game.remove_player(3)
	check(view.perspective(p)==game.players[2],"spectator fallback")
	game.next_wave()
	check(view.perspective(p)==p and p.hp==100,"return next round")
	game.leave()
	game.queue_free()
	await create_timer(0.3).timeout
	print("Survival failures: ",failures)
	quit(1 if failures else 0)
