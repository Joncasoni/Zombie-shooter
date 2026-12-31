extends SceneTree
# Run host and guest on loopback with -- --host and -- --join 127.0.0.1.
var game
var guest := false
var frames := 0
var joined := 0
var saw_offer := false
var saw_throw := false
var saw_burst := false
var done := false

func _initialize():
	guest = "--join" in OS.get_cmdline_user_args()
	game = load("res://main.tscn").instantiate()
	root.add_child.call_deferred(game)

func _physics_process(_dt):
	if done:
		return false
	frames += 1
	if frames>1100:
		printerr("Cyber LAN timeout ",joined," ",saw_offer," ",saw_throw," ",saw_burst)
		quit(1)
		return false
	if game.players.size()!=2:
		return false
	joined += 1
	var peer = game.players.values().filter(func(p): return p!=game.players[1])[0]
	if not guest and joined==1:
		game.waiting = false
		game.next_wave()
		game.countdown = 30
		game.station.set_power(true)
		game.station.set_doors(127)
		peer.position = game.Station.STATIONS[2]+Vector3.BACK*1.96
		peer.offer = peer.CYBER
		peer.points = 950
	if peer.offer==peer.CYBER:
		saw_offer = true
	if guest and joined in [24,30,80,108]:
		var event := InputEventKey.new()
		event.keycode = KEY_E if joined<50 else KEY_G
		event.pressed = joined in [24,80]
		Input.parse_input_event(event)
		Input.flush_buffered_events()
	if peer.grenades==1 and peer.points==0 and peer.guns==[0,-1]:
		saw_throw = true
	if saw_throw and game.cyber.flights.is_empty() and game.cyber.get_child_count()>0:
		saw_burst = true
	if not guest and joined==150:
		game.spawn_drop(game.Pickup.MAX_AMMO,game.players[1].position)
	if joined>185:
		done = true
		var ok = saw_offer and saw_throw and saw_burst and peer.grenades==2 and game.players[1].grenades==-1
		print("LAN cyber ",ok," offer ",saw_offer," throw ",saw_throw," burst ",saw_burst," count ",peer.grenades)
		finish.call_deferred(ok)
	return false

func finish(ok: bool):
	await create_timer(0.8).timeout
	game.leave()
	game.queue_free()
	await create_timer(0.25).timeout
	quit(0 if ok else 1)
