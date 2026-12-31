extends SceneTree

var game
var guest := false
var seen_death := false
var seen_respawn := false
var frames := 0
var done := 0

func _initialize():
	guest = "--join" in OS.get_cmdline_user_args()
	game = load("res://main.tscn").instantiate()
	root.add_child.call_deferred(game)

func _physics_process(_dt):
	if done>=30:
		return false
	frames += 1
	if frames>1200:
		printerr("LAN timeout")
		quit(1)
		return false
	if game.finished and game.view.results.visible:
		done += 1
		if done==1:
			assert(seen_death and seen_respawn)
			assert(game.final_scores[0][2]==8)
			print("Gun Game winner synced ",game.final_scores)
		if done==30:
			finish.call_deferred()
		return false
	if game.players.size()!=2:
		return false
	assert(game.gun_game and game.station.opened==127)
	var host = game.players[1]
	var opponent = game.players.values().filter(func(p): return p!=host)[0]
	if opponent.dead:
		seen_death = true
	elif seen_death:
		seen_respawn = true
	if guest:
		return false
	if game.waiting:
		game.launch_match()
		game.countdown = 0.5
	if game.countdown<=0 and not opponent.dead:
		if host.kills==1 and opponent.hp==100:
			host.kills = 7
			game.equip_stage(host)
		host.position = Vector3(0,0.04,2)
		opponent.position = Vector3(0,0.04,-2)
		if frames%18==0:
			game.shoot(host,game.Actor.GUNS[host.weapon])
	return false

func finish():
	game.leave()
	game.queue_free()
	await create_timer(0.5).timeout
	quit()
