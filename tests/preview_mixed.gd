extends Node
# F6 solo practice. Select a different round in the Inspector.
@export_range(1,100) var start_round := 6

func _ready():
	var game = preload("res://main.tscn").instantiate()
	add_child(game)
	game.begin("solo")
	if start_round>1:
		game.wave = start_round-1
		game.next_wave()
		var p = game.players[1]
		p.points = 2500
		p.buy(0)
		game.countdown = 3
