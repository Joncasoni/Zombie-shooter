extends Node
# F6 optical test. Right/left browse all ranged stages, space replays a shot.
var game
var player
var stage := 0
var clock := 0.0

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
	select_stage(0)

func select_stage(index: int):
	stage = wrapi(index,0,11)
	game.equip_stage(player,stage)
	game.view.update_display(player,0.1)
	clock = 0.0

func fire():
	player.shots += 1
	game.shoot(player,game.Actor.WEAPONS[stage])

func _input(event: InputEvent):
	if not game.active or not event is InputEventKey or not event.pressed or event.echo:
		return
	match event.keycode:
		KEY_RIGHT: select_stage(stage+1)
		KEY_LEFT: select_stage(stage-1)
		KEY_SPACE: clock = 0.29
		KEY_ESCAPE: get_tree().quit()

func _physics_process(dt: float):
	var elapsed := dt*0.24
	var previous := clock
	clock = fmod(clock+elapsed,1.0)
	game.advance_bolts(elapsed)
	if previous<0.3 and clock>=0.3:
		fire()
	game.view.update_display(player,elapsed)
