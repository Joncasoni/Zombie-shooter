extends Node

# F6 preview only. Keep each reward outside the others' collection radii.
func _ready():
	var game = preload("res://main.tscn").instantiate()
	add_child(game)
	game.begin("solo")
	game.station.set_power(true)
	game.countdown = 25
	var player = game.players[1]
	player.position = Vector3(0,0.04,3)
	player.rotation.y = 0
	player.pitch = -0.24
	for kind in [game.Pickup.INFINITE,game.Pickup.SWORD,game.Pickup.MAX_AMMO]:
		game.spawn_drop(kind,Vector3((kind-1)*2.1,0,0))
