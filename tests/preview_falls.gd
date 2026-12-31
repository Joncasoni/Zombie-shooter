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
	player.pitch = -0.10
	spawn_lineup()

var direction := 1.0

func spawn_lineup():
	for kind in 5:
		var alien = game.spawn_at(Vector3((kind-2)*2.12,0,0),true)
		alien.specialize(kind)
		alien.rotation.y = PI-(kind-2)*0.30
		alien.collision_layer = 0
		alien.fall_side = direction
		lineup.append(alien)

func _physics_process(dt: float):
	if not game.active:
		for alien in lineup:
			alien.queue_free()
		set_physics_process(false)
		return
	if game.view.overlay.visible:
		return
	var elapsed := dt*0.7
	clock += elapsed
	for alien in lineup:
		if clock<0.6:
			alien.cooldown = alien.STRIKE_INTERVAL+0.6-clock
			alien.animate(elapsed,0)
		else:
			alien.collapse(elapsed)
	if clock>=2.05:
		for alien in lineup:
			alien.queue_free()
		lineup.clear()
		clock = 0.0
		direction *= -1
		spawn_lineup()
