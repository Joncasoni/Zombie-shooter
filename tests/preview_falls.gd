extends Node
# F6. Alternate two volleys from opposite sides of a stationary lineup.
var game
var lineup := []
var clock := 0.0
var direction := 1.0

func _ready():
	game = preload("res://main.tscn").instantiate()
	add_child(game)
	game.begin("solo")
	game.station.set_power(true)
	game.countdown = 0
	game.spawn_delay = 3600
	var player = game.players[1]
	player.position = Vector3(0,0.04,3.1)
	player.pitch = -0.14
	spawn_lineup()

func spawn_lineup():
	for kind in 5:
		var alien = game.spawn_at(Vector3((kind-2)*1.85,0,-2.6),true)
		alien.specialize(kind)
		alien.rotation.y = PI-(kind-2)*0.23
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
	clock += dt
	for i in range(lineup.size()-1,-1,-1):
		var alien = lineup[i]
		if clock<0.5+0.15*i:
			alien.animate(dt,0)
		else:
			game.retire_alien(alien,i,alien.basis*Vector3(0.45,0,1)*direction)
			lineup.remove_at(i)
	if clock>=3.55:
		clock = 0.0
		direction *= -1
		spawn_lineup()
