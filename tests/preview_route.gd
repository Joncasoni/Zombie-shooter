extends Node
# F6. Left/Right tour the route. Space toggles the current grid state.
const VIEWS = [
	[Vector3(-15,.04,0),1.86,.18],
	[Vector3(0,.04,8.4),PI,.18],
	[Vector3(-.5,.04,28),-PI/2,.14],
	[Vector3(22,.04,27),0,.12],
	[Vector3(21,.04,28),PI,.23],
	[Vector3(27,.04,0),-PI/2,.16],
	[Vector3(-27,.04,0),PI/2,.17],
	[Vector3(1,.04,30),PI,.16],
	[Vector3(28,.04,28),-PI/2,.08],
	[Vector3(16,.04,23.5),-1.04,.18],
	[Vector3(12,.04,32),.78,.14],
]
var game
var index := 0
var live := true

func _ready():
	game = preload("res://main.tscn").instantiate()
	add_child(game)
	game.begin("solo")
	game.set_physics_process(false)
	game.station.set_doors(127)
	game.countdown = 0
	game.players[1].suited = true
	game.players[1].model.visible = false
	show_view()

func show_view():
	var p = game.players[1]
	p.position = VIEWS[index][0]
	p.rotation.y = VIEWS[index][1]
	p.pitch = VIEWS[index][2]
	game.station.set_power(live)
	game.station.advance(1.8)
	game.view.update_display(p,.1)

func _physics_process(dt):
	if game.active and not game.view.overlay.visible:
		game.station.advance(dt)
		game.view.update_display(game.players[1],dt)

func _input(event):
	if game.active and event is InputEventKey and event.pressed and not event.echo:
		match event.keycode:
			KEY_LEFT,KEY_RIGHT: index = wrapi(index+(1 if event.keycode==KEY_RIGHT else -1),0,VIEWS.size())
			KEY_SPACE: live = not live
			_: return
		show_view()
