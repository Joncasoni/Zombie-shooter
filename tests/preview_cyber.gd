extends Node
# F6 only. Face the powered cabinet, buy, turn around and throw down the range.
func _ready():
	var game = preload("res://main.tscn").instantiate()
	add_child(game)
	game.begin("solo")
	game.station.set_doors(127)
	game.station.set_power(true)
	game.countdown = 35
	var p = game.players[1]
	p.position = game.Station.STATIONS[2]+Vector3(0,0.04,1.96)
	p.rotation.y = 0
	p.pitch = -0.13
	p.points = 950
	p.offer = p.CYBER
	game.spawn_drop(game.Pickup.MAX_AMMO,p.position+Vector3.RIGHT*2.15)
