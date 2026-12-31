extends SceneTree

class Recorder extends "res://feedback.gd":
	var steps := []
	var grunts := []
	func play(clip: AudioStream,pos: Vector3,db: float,_pitch: float,local:=false):
		if clip==ALIEN_WALK:
			steps.append([pos,db,local])
		if clip==PLAYER_HIT:
			grunts.append([db,local])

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
	check(r.grunts==[[-3.0,true]],"one quiet grunt on damage only")
	var pack := {}
	for i in 6:
		var z := Node3D.new()
		r.add_child(z)
		z.position = Vector3(7-i,0,0)
		pack[i] = z
	r.alien_steps(pack,Vector3.ZERO,0.1)
	for i in 4:
		for z in pack.values():
			z.position.z += 0.6
		r.alien_steps(pack,Vector3.ZERO,0.1)
	check(r.steps.size()==1 and r.steps[0][0].x==2 and r.steps[0][1]==-12 and not r.steps[0][2],"nearest skitter and pack cooldown")
	r.alien_steps(pack,Vector3.ZERO,1)
	check(r.steps.size()==1,"stationary aliens stay silent")
	for i in 3:
		for z in pack.values():
			z.position.z += 0.6
		r.alien_steps(pack,Vector3.ZERO,0.5)
	check(r.steps.size()==2,"resume after cooldown")
	for i in 5:
		for z in pack.values():
			z.position.z += 0.6
		r.alien_steps(pack,Vector3.LEFT*20,0.5)
	check(r.steps.size()==2,"distant pack stays silent")
	r.alien_steps({},Vector3.ZERO,0.1)
	check(r.alien_strides.is_empty(),"removed aliens cleaned up")
	game.leave()
	game.queue_free()
	await create_timer(0.25).timeout
	print("Foley failures: ",failures)
	quit(1 if failures else 0)
