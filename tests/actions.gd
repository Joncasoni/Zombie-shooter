extends SceneTree

var game
var failures := 0

func check(ok: bool, title: String):
	if not ok:
		failures += 1
		printerr("FAIL: ",title)

func _initialize():
	run.call_deferred()

func key(code: Key,pressed: bool):
	var e := InputEventKey.new()
	e.keycode = code
	e.pressed = pressed
	Input.parse_input_event(e)

func target(pos: Vector3,id: int):
	var actor = game.spawn_at(pos,true)
	actor.hp = 120
	game.infected[id] = actor
	return actor

func run():
	game = load("res://main.tscn").instantiate()
	root.add_child(game)
	game.begin("solo")
	game.loot_rng.seed = 43 # Keep the ordinary knife test free from random sword drops.
	game.countdown = 20
	var p = game.players[1]
	for i in 15:
		await physics_frame
	key(KEY_SPACE,true)
	for i in 16:
		await physics_frame
	check(p.position.y>0.7,"jump height")
	for i in 35:
		await physics_frame
	check(p.is_on_floor(),"holding jump does not repeat")
	key(KEY_SPACE,false)
	var from: Vector3 = p.position
	target(from+Vector3.FORWARD*1.1,501)
	var far = target(from+Vector3.FORWARD*2.2,502)
	var behind = target(from+Vector3.BACK*0.8,503)
	key(KEY_V,true)
	for i in 18:
		await physics_frame
	check(p.kills==1 and p.points==110 and p.magazines[0]==12,"knife kill and ammunition")
	check(far.hp==120 and behind.hp==120,"single target and forward arc")
	check(game.view.knife.visible,"animated knife")
	for i in 33:
		await physics_frame
	check(not game.view.knife.visible and p.blade_time==0,"knife retraction")
	key(KEY_V,false)
	p.position = Vector3(0,0,-5.2)
	var blocked = target(Vector3(0,0,-6.7),504)
	game.knife_contact(p)
	check(blocked.hp==120,"bulkhead blocks knife")
	game.leave()
	await physics_frame
	game.queue_free()
	await create_timer(0.25).timeout
	print("Movement and melee failures: ",failures)
	quit(1 if failures else 0)
