extends SceneTree
# Launch two processes with -- --host and -- --join 127.0.0.1.
var game
var guest := false
var done := false
var started := false
var frames := 0

func _initialize():
	game = load("res://main.tscn").instantiate()
	root.add_child.call_deferred(game)
	guest = "--join" in OS.get_cmdline_user_args()

func _physics_process(_dt):
	if done: return false
	frames += 1
	if frames>900:
		printerr("FAIL LAN evolutions timeout")
		quit(1)
		return false
	if game.players.size()!=2: return false
	var host = game.players[1]
	var other = game.players.values().filter(func(p): return p!=host)[0]
	if not guest and not started:
		started = true
		game.waiting = false
		game.next_wave()
		game.countdown = 40
		game.station.set_doors(127)
		game.station.set_power(true)
		host.position = Vector3(26,0,18)
		host.buttons = game.USE
		game.handle_gun(host,0.016)
		other.position = Vector3(29.5,0,14)
		other.points = 18000
		other.guns[0] = 6
		other.buttons = game.USE
		for i in 4:
			game.handle_gun(other,0.016)
		other.evo_charge[0] = 13
		game.shoot(other,other.GUNS[6])
	if game.station.powered and game.station.lighting.washes[6].light_energy>6 and game.station.opened==127 and host.suited and not other.suited and other.mods[0].size()==3 and other.is_evolved() and other.evo_charge[0]==14 and not host.is_evolved() and other.points==0 and host.mods[0].is_empty():
		done = true
		finish.call_deferred()
	return false

func finish():
	await create_timer(0.8 if guest else 1.5).timeout
	print("LAN evolutions passed on ", "guest" if guest else "host")
	game.leave()
	game.queue_free()
	await create_timer(0.5).timeout
	quit()
