extends Node
# F6 shortcut for playtesting the two new encounters. Excluded from exports.
@export var start_round := 10

func _ready():
	var game = preload("res://main.tscn").instantiate()
	add_child(game)
	game.wave = start_round-1
	game.begin("solo")
	game.station.set_doors(127)
	game.station.set_power(true)
	var player = game.players[1]
	player.points = 10650
	player.buy(0)
	player.shield = player.SHIELD_CAPACITY
	game.countdown = 10
