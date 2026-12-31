extends Node
# F6 preview with no wave spawns. Walk through the open rooms during the cycle.
var game
var clock := 0.0

func _ready():
	game = preload("res://main.tscn").instantiate()
	add_child(game)
	game.begin("solo")
	game.countdown = 0
	game.spawn_delay = 3600
	game.station.set_doors(127)
	game.station.advance(1.6)
	var player = game.players[1]
	player.position = Vector3(0,0.04,12.7)
	player.rotation.y = PI
	player.pitch = 0.27

func _physics_process(dt: float):
	if not game.active:
		set_physics_process(false)
		return
	if game.view.overlay.visible:
		return
	clock = fmod(clock+dt,9.0)
	var powered := clock>=2.8
	if powered!=game.station.powered:
		game.station.set_power(powered)
