extends SceneTree
# Run once with -- --host and again with -- --join 127.0.0.1.
var game
var guest := false
var frames := 0
var joined := 0
var saw_hold := false
var done := false

func _initialize():
	game = load("res://main.tscn").instantiate()
	root.add_child.call_deferred(game)
	guest = "--join" in OS.get_cmdline_user_args()

func _physics_process(_dt):
	if done:
		return false
	frames += 1
	if frames>1000:
		printerr("FAIL LAN revive timed out")
		quit(1)
	if game.view and game.view.results.visible:
		done = true
		finish.call_deferred()
		return false
	if game.players.size()!=2:
		return false
	joined += 1
	var host = game.players[1]
	if not guest and joined==1:
		game.waiting = false
		game.next_wave()
		game.countdown = 40
		host.offer = 7
		host.points = 950
		host.buy(2)
		host.down(game.BLEED_SECONDS)
		for id in game.players:
			if id!=1:
				game.players[id].position = host.position+Vector3.FORWARD*1.3
	if guest and joined==18:
		var key := InputEventKey.new()
		key.keycode = KEY_E
		key.pressed = true
		Input.parse_input_event(key)
	if host.bleed_left>0 and host.revive_progress>1:
		saw_hold = true
	if saw_hold and host.hp>=75 and host.bleed_left==0 and host.guns==[0,7] and joined>260 and not guest:
		host.kills = 18
		for player in game.players.values():
			player.down(game.BLEED_SECONDS)
	return false

func finish():
	# Guest must still see the same report after host exits.
	await create_timer(1.4 if guest else 0.5).timeout
	var rows = game.final_scores
	var ok = saw_hold and game.view.results.visible and rows.size()==2 and rows[0].slice(2)==[18,0,2,0] and rows[1].slice(2)==[0,1,1,0]
	print("LAN revive and results ",ok," on ", "guest" if guest else "host")
	game.view.results.leave.pressed.emit()
	game.queue_free()
	await create_timer(0.25).timeout
	quit(0 if ok else 1)
