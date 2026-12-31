extends SceneTree

var game
var frame := 0
var ready_frames := 0
var guest := false
var shooter := false
var checked := false
var spawned := false
var done := false
var airborne := false
var slashed := false

func shared_state_ok() -> bool:
	var host = game.players.get(1)
	if host==null or game.station.opened!=1 or game.seals[0]!=1 or game.wave!=1 or game.remaining!=12:
		return false
	if host.refill_price()!=450 or host.sword_time<=0 or host.shield!=16 or game.station.door_price()!=1000:
		return false
	for player in game.players.values():
		if player.infinite_time<=0 or player.max_ammo_notice<=0:
			return false
	for item in game.drops.values():
		if item.kind==game.Pickup.SWORD and item.position.x==4.0:
			return game.station.powered and host.points==0 and host.slot==0 and host.guns==[3,4] and host.tiers==[1,2] and host.magazines==[42,14] and host.reserves==[210,42]
	return false

func _initialize():
	game = load("res://main.tscn").instantiate()
	game.loot_rng.seed = 43
	root.add_child.call_deferred(game)
	var args := OS.get_cmdline_user_args()
	guest = "--join" in args
	shooter = "--shooter" in args

func _physics_process(_dt):
	if done:
		return false
	frame += 1
	if frame>1100:
		print("FAIL timeout: ",game.players.size())
		quit(1)
	if ready_frames>0 and game.players.size()!=4:
		checked = checked and shared_state_ok()
		print("RESULT ",checked," after disconnect")
		finish.call_deferred()
		return false
	if game.players.size()!=4:
		return false
	ready_frames += 1
	var mine = game.players[game.multiplayer.get_unique_id()]
	if ready_frames==1:
		print("Connected four, local ID ",game.multiplayer.get_unique_id())
	if not guest:
		for id in game.players:
			if id!=1:
				airborne = airborne or game.players[id].position.y>0.52
				slashed = slashed or game.players[id].blade_time>0
		game.countdown = 5
		if ready_frames==10:
			mine.position = Vector3(0,0,-4.5)
			mine.points = 750
			mine.buttons = 8
			game.handle_gun(mine,0.017)
			game.seals[0] = 1
		if ready_frames==30:
			game.station.set_power(true)
			mine.position = game.Station.STATIONS[2]+Vector3.BACK
			mine.points = 1900
			mine.buttons = game.USE
			mine.offer = 4
			mine.quality = 2
			game.handle_gun(mine,0.017)
			mine.magazines[1] = 9
			mine.reserves[1] = 17
			mine.swap_guns()
			mine.offer = 3
			mine.quality = 1
			game.handle_gun(mine,0.017)
		if ready_frames==65:
			mine.refills = 2
			mine.shield = 50
			mine.take_hit(34)
			game.spawn_drop(game.Pickup.MAX_AMMO,mine.position)
			game.spawn_drop(game.Pickup.INFINITE,mine.position)
			game.spawn_drop(game.Pickup.SWORD,mine.position)
			game.spawn_drop(game.Pickup.SWORD,Vector3(4,0,-3))
		if ready_frames == 1:
			var key := InputEventKey.new()
			key.keycode = KEY_F
			key.pressed = true
			Input.parse_input_event(key)
		if ready_frames>=20 and not spawned and game.infected.is_empty():
			for id in game.players:
				var player = game.players[id]
				if id!=1 and player.buttons&1:
					var z = game.spawn_at(player.position+Vector3(0,0,-1.35),true)
					spawned = true
					z.hp = 35
					game.infected[100] = z
					break
		for id in game.players:
			var player = game.players[id]
			if player.kills==1 and player.points==110 and id!=1:
				checked = true
	elif shooter:
		if ready_frames == 1:
			var click := InputEventMouseButton.new()
			click.button_index = MOUSE_BUTTON_LEFT
			click.pressed = true
			Input.parse_input_event(click)
		if ready_frames==48:
			for code in [KEY_V,KEY_SPACE]:
				var action := InputEventKey.new()
				action.keycode = code
				action.pressed = true
				Input.parse_input_event(action)
		if mine.points==110 and mine.kills==1:
			if not checked:
				print("Guest received kill and 110 points")
			checked = true
	else:
		checked = mine.points==0 and mine.kills==0
	if ready_frames >= (120 if guest else 200):
		checked = checked and shared_state_ok()
		print("RESULT ", checked," Kills ",mine.kills," points ",mine.points)
		finish.call_deferred()
	return false


func finish():
	done = true
	if not guest:
		print("Host observed guest jump and strike: ", airborne," / ",slashed)
		checked = checked and airborne and slashed
		# Keep the server available while other guests inspect the last snapshot.
		await create_timer(0.5).timeout
	game.leave()
	game.queue_free()
	await create_timer(0.35).timeout
	quit(0 if checked else 1)
