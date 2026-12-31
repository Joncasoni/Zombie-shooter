extends Node
# Solo F6 fitting room. The two display actors are outside the simulation roster.
var game
var pair := []
var elapsed := 0.0

func _ready():
	game = preload("res://main.tscn").instantiate()
	add_child(game)
	game.begin("solo")
	game.station.set_power(true)
	game.countdown = 3600
	var player = game.players[1]
	player.position = Vector3(0,0.04,2.3)
	player.pitch = -0.22
	for index in 2:
		var actor = game.spawn_at(Vector3((index-0.5)*1.7,0.04,0),false)
		actor.suited = index==1
		actor.held_gun.mesh = game.station.outfitter.model(1)
		actor.rotation.y = PI+0.35 if index==0 else -0.45
		pair.append(actor)

func _physics_process(dt: float):
	if not game.active:
		for actor in pair:
			actor.queue_free()
		set_physics_process(false)
		return
	if game.view.overlay.visible:
		return
	elapsed = fmod(elapsed+dt,12.0)
	var scout = pair[0]
	if elapsed>=8:
		if not scout.crawling():
			scout.down(45)
		scout.rotation.y = 2.15
		scout.position = Vector3(-0.25,0.04,-0.6)-scout.basis.z*(elapsed-8)*0.62
	else:
		if scout.crawling():
			scout.stand_up(100)
		scout.rotation.y = PI+0.35
		scout.position = Vector3(-0.85,0.04,0)
		scout.pitch = 0.29*sin(elapsed*1.7)
	pair[1].rotation.y = -0.45+TAU*smoothstep(2,11,elapsed)
	for actor in pair:
		actor.animate(dt,0)
