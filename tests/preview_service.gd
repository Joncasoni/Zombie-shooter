extends Node
# F6 material review. Arrows choose a gun, rack or door. Space toggles power.
var game
var player
var clock := 0.0
var shot := 0
var powered := true

func _ready():
	game = preload("res://main.tscn").instantiate()
	add_child(game)
	game.begin("solo")
	game.set_physics_process(false)
	game.countdown = 0
	player = game.players[1]
	player.model.visible = false
	show_view()

func show_view():
	clock = 0
	game.station.set_power(powered)
	player.position = [Vector3(0,.04,3),Vector3(0,.04,3),Vector3(-4.15,.04,-3.7),Vector3(-.66,.04,-3.1)][shot]
	player.pitch = [ -0.055,-0.055,-0.075,0.055 ][shot]
	player.guns[0] = 0 if shot==0 else 1
	player.magazines[0] = player.max_magazine()
	advance(0.05)

func advance(dt: float):
	clock = fmod(clock+dt,4.0)
	game.station.advance(dt)
	player.reload_time = player.reload_duration()*(1.0-(clock-0.8)/2.8) if shot<2 and clock>=0.8 and clock<3.6 else 0.0
	game.view.update_display(player,dt)
	game.view.weapon.visible = shot<2

func _physics_process(dt: float):
	if game.active and not game.view.overlay.visible:
		advance(dt)

func _input(event: InputEvent):
	if event is InputEventKey and event.pressed and not event.echo and game.active:
		match event.keycode:
			KEY_LEFT,KEY_RIGHT: shot = wrapi(shot+(1 if event.keycode==KEY_RIGHT else -1),0,4)
			KEY_SPACE: powered = not powered
			_: return
		show_view()
