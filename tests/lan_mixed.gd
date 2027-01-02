extends SceneTree
# Two processes, -- --host and -- --join 127.0.0.1.
var game
var guest := false
var started := false
var done := false
var frames := 0

func _initialize():
	guest = "--join" in OS.get_cmdline_user_args()
	game = load("res://main.tscn").instantiate()
	root.add_child.call_deferred(game)

func _physics_process(_dt):
	if done:
		return false
	frames += 1
	if frames>900:
		printerr("FAIL LAN mixed round timeout")
		quit(1)
		return false
	if game.players.size()!=2:
		return false
	if not guest and not started:
		started = true
		game.waiting = false
		game.wave = 11
		game.next_wave()
		game.countdown = 40
		game.spawn_delay = 1
		# Round 12 has 52 enemies. Advance to the two mixed slots,
		# retaining only their actors for the next replicated snapshot.
		for order in range(1,36):
			game.remaining -= 1
			var vent := order%4
			game.pressure[vent] = .01
			game.seals[vent] = 0
			game.breaches(.02,game.players.values())
			if order not in [17,35]:
				game.infected[game.serial].queue_free()
				game.infected.erase(game.serial)
	if game.wave==12 and game.remaining==17 and game.infected.size()==2:
		var hp := {}
		for z in game.infected.values():
			hp[z.species] = z.hp
		if hp.get(game.Actor.Species.SIPHON)==318 and hp.get(game.Actor.Species.WARDEN)==482:
			done = true
			finish.call_deferred()
	return false

func finish():
	await create_timer(.6 if guest else 1.3).timeout
	print("LAN mixed wave passed on ", "guest" if guest else "host")
	game.leave()
	game.queue_free()
	await create_timer(.5).timeout
	quit()
