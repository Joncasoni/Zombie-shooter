extends Node
# F6 preview. Alternate the knife and survival sword at 40% speed.
var game
var player
var clock := 0.0
var sword := false

func _ready():
	game = preload("res://main.tscn").instantiate()
	add_child(game)
	game.begin("solo")
	game.set_physics_process(false)
	game.station.set_power(true)
	game.station.advance(2.0)
	game.countdown = 0
	player = game.players[1]
	player.position = Vector3(0,0.04,2.5)

func _physics_process(dt: float):
	if not game.active:
		return
	clock += dt*0.4
	if clock>=1.1:
		clock -= 1.1
		sword = not sword
	player.sword_time = 9.0 if sword else 0.0
	player.blade_time = maxf(0,game.Actor.SWING-(clock-0.32)) if clock>=0.32 else 0.0
	game.view.update_display(player,dt*0.4)
