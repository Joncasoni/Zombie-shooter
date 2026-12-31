extends SceneTree
# Launch two processes with -- --host and -- --join 127.0.0.1.
var game
var guest := false
var frames := 0
var joined := 0
var crawled := false
var watched := false
var done := false

func _initialize():
	guest = "--join" in OS.get_cmdline_user_args()
	game = load("res://main.tscn").instantiate()
	root.add_child.call_deferred(game)

func _physics_process(_dt):
	if done:
		return false
	frames += 1
	if frames>900:
		printerr("LAN crawl timeout ",joined," ",crawled," ",watched)
		quit(1)
		return false
	if game.players.size()!=2:
		return false
	joined += 1
	var host = game.players[1]
	var peer = game.players.values().filter(func(p): return p!=host)[0]
	if not guest and joined==1:
		game.waiting = false
		game.next_wave()
		game.countdown = 30
		host.position = Vector3(-2,0.03,2)
		host.callsign = "Relay"
		host.pitch = 0.23
		peer.position = Vector3(2,0.03,2)
		peer.down(2.0)
	if guest and joined in [8,80]:
		var event := InputEventKey.new()
		event.keycode = KEY_W
		event.pressed = joined==8
		Input.parse_input_event(event)
	if peer.crawling() and peer.position.z<1.5 and peer.position.z>0.4:
		crawled = true
	if peer.dead:
		if guest:
			var camera = game.view.camera
			if camera.global_position.distance_to(host.position+Vector3.UP*host.eye)<0.05 and absf(camera.global_rotation.x-0.23)<0.01 and "SPECTATING    Relay" in game.view.prompt.text and not host.model.visible:
				watched = true
		else:
			watched = peer.position.z<1.5
	if not guest and joined==215:
		game.next_wave()
	if game.wave==2 and peer.hp>0 and joined>235:
		done = true
		var returned = not guest or (game.view.watching==0 and host.model.visible and not peer.model.visible and "SPECTATING" not in game.view.prompt.text)
		print("Crawl / spectate / return ",crawled," ",watched," ",returned)
		finish.call_deferred(crawled and watched and returned)
	return false

func finish(ok: bool):
	await create_timer(1.0).timeout
	game.leave()
	game.queue_free()
	await create_timer(0.25).timeout
	quit(0 if ok else 1)
