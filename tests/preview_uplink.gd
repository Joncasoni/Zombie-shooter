extends Node
# F6 inspection scene. F4 cycles through the three exterior sightlines.
const VIEWS := [Vector3(21,0.04,27.6),Vector3(27,0.04,0),Vector3(-27,0.04,0)]
var game
var index := 0

func _ready():
	game = preload("res://main.tscn").instantiate()
	add_child(game)
	game.begin("solo")
	game.countdown = 0
	game.spawn_delay = 3600
	game.station.set_doors(127)
	game.station.set_power(true)
	game.station.advance(1.6)
	game.players[1].suited = true
	move_to_view()

func _input(event: InputEvent):
	if game.active and event is InputEventKey and event.pressed and not event.echo and event.keycode==KEY_F4:
		index = (index+1)%VIEWS.size()
		move_to_view()

func move_to_view():
	var player = game.players[1]
	player.position = VIEWS[index]
	player.velocity = Vector3.ZERO
	player.rotation.y = [PI,-PI/2,PI/2][index]
	player.pitch = 0.16
