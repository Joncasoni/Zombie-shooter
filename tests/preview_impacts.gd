extends Node
# F6 inspection scene. Detached actors never enter the host's live enemy list.
var game
var lineup := []
var clock := 0.0

func _ready():
	game = preload("res://main.tscn").instantiate()
	add_child(game)
	game.begin("solo")
	game.station.set_power(true)
	game.countdown = 0
	game.spawn_delay = 3600
	var player = game.players[1]
	player.position = Vector3(0,0.04,5.7)
	player.pitch = -0.07
	for kind in 5:
		var alien = game.spawn_at(Vector3((kind-2)*2.12,0,0),true)
		alien.specialize(kind)
		alien.rotation.y = PI-(kind-2)*0.30
		alien.collision_layer = 0
		lineup.append(alien)

func _physics_process(dt: float):
	if not game.active:
		for alien in lineup:
			alien.queue_free()
		set_physics_process(false)
		return
	if game.view.overlay.visible:
		return
	var elapsed := dt*0.4
	var previous := clock
	clock += elapsed
	for alien in lineup:
		for moment in [0.3,1.0,1.13]:
			if previous<moment and clock>=moment:
				alien.hp -= 1
		if clock>=1.85:
			alien.hp = 100
		alien.animate(elapsed,0)
	clock = fmod(clock,1.85)
