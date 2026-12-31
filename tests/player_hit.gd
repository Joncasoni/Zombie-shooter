extends SceneTree

class Recorder extends "res://feedback.gd":
	var grunts := []
	func play(clip: AudioStream,_pos: Vector3,db: float,pitch: float,local:=false):
		if clip==PLAYER_HIT:
			grunts.append([db,pitch,local])

var failures := 0

func check(ok: bool, title: String):
	if not ok:
		printerr("FAIL ",title)
		failures += 1

func _initialize():
	run.call_deferred()

func run():
	var game = load("res://main.tscn").instantiate()
	root.add_child(game)
	game.begin("solo")
	var p = game.players[1]
	var r = Recorder.new()
	game.add_child(r)
	r.add_child(r.voices)
	r.tick(game,p,0.016)
	p.hp -= 34
	r.tick(game,p,0.016)
	r.tick(game,p,0.016)
	p.hp += 1
	r.tick(game,p,0.016)
	check(r.grunts==[[0.0,1.0,true]],"one quiet grunt on damage only")
	check(absf(r.PLAYER_HIT.get_length()-0.34)<0.002,"approved grunt length")
	game.add_player(2)
	var guest = game.players[2]
	guest.hp = 70
	r.tick(game,p,0.016)
	guest.hp -= 10
	r.tick(game,p,0.016)
	check(r.grunts==[[0.0,1.0,true],[-5.0,1.0,false]],"guest takes damage after joining")
	game.leave()
	game.queue_free()
	await create_timer(0.25).timeout
	print("Foley failures: ",failures)
	quit(1 if failures else 0)
