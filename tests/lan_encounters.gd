extends SceneTree
# Run two instances with -- --host and -- --join 127.0.0.1.
var game
var guest := false
var frames := 0
var joined := 0
var done := false
var saw_tail := false
var saw_entry := false
var saw_impact := false

func _initialize():
	game = load("res://main.tscn").instantiate()
	root.add_child.call_deferred(game)
	guest = "--join" in OS.get_cmdline_user_args()

func _physics_process(_dt):
	if done: return false
	frames += 1
	if frames>1000:
		printerr("FAIL LAN encounters timeout")
		quit(1)
	if game.players.size()!=2: return false
	joined += 1
	if not guest and joined in [1,90]:
		game.waiting = false
		game.wave = 9 if joined==1 else 19
		game.next_wave()
		game.countdown = 40
		for old in game.infected.values(): old.queue_free()
		game.infected.clear()
		game.spawn_delay = 1
		game.pressure[0] = 0.01
		game.seals[0] = 0
		game.breaches(0.02,game.players.values())
		var z = game.infected[game.serial]
		if z.eclipse:
			z.eclipse.phase = 1.1
			z.hp -= 80
		else:
			z.cooldown = 1.32
	if not guest and joined==60:
		var target = game.infected[game.serial]
		target.hp = 0
		game.resolve_kill(game.players[1],target,Vector3.RIGHT)
	for body in game.fallen:
		if body.tail and (body.basis*body.fall_push).x>0.2:
			saw_impact = true
	for a in game.infected.values():
		if a.tail and a.cooldown>1.12 and game.wave==10: saw_tail = true
		if a.eclipse and a.entry_vent==0: saw_entry = true
		if saw_tail and saw_impact and saw_entry and a.eclipse and a.eclipse.visible and a.boss_max_hp==5238 and a.hp==5158 and game.view.boss_status.visible:
			done = true
			finish.call_deferred()
	return false

func finish():
	await create_timer(0.8 if guest else 1.6).timeout
	print("LAN encounters passed on ", "guest" if guest else "host")
	game.leave()
	game.queue_free()
	await create_timer(0.4).timeout
	quit()
