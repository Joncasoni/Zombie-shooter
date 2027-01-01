extends Node
# F6. Arrow keys select a camera, Space switches grid, M toggles movement.
var game
var player
var hunter
var far
# Watch Floor, Power Hall, air return, then the six wings and upper walk.
const VIEWS = [
	Vector3(0,0.04,3),Vector3(0,0.04,8.9),Vector3(-8,0.04,3),
	Vector3(0,0.04,-9),Vector3(15,0.04,0),Vector3(-15,0.04,0),
	Vector3(-22,0.04,-11),Vector3(16,0.04,14),Vector3(-4,0.04,28),
	Vector3(-1,4.04,-19)
]
const HEADINGS = [0.0,PI,0.0,0.0,-PI/2,PI/2,0.0,-PI/2,-PI/2,PI/2]
var shot := 0
var powered := false
var motion := false
var elapsed := 0.0

func _ready():
	game = preload("res://main.tscn").instantiate()
	add_child(game)
	game.begin("solo")
	game.set_physics_process(false)
	game.countdown = 0
	player = game.players[1]
	player.model.visible = false
	hunter = game.spawn_at(Vector3.ZERO,true)
	far = game.spawn_at(Vector3.ZERO,true)
	frame()

func frame():
	var hall := shot==1
	game.station.set_power(powered)
	player.position = VIEWS[shot]
	player.rotation.y = HEADINGS[shot]
	player.pitch = 0.095 if hall else (0.07 if shot==3 else -0.065)
	far.visible = shot<3
	hunter.rotation.y = player.rotation.y+PI+0.25
	far.rotation.y = player.rotation.y+PI-0.22
	elapsed = 0
	pose(0.1)

func pose(dt: float):
	var offset := (0.6 if shot==9 else 1.7)*sin(elapsed*1.45) if motion else 0.0
	var local := Vector3(-1.46,0,-4.78) if shot<3 else Vector3(-1.3,0,-4.6)
	hunter.position = player.position+player.basis*(local+Vector3.RIGHT*offset)
	far.position = player.position+player.basis*Vector3(2.7-offset,0,-11.7 if shot==1 else -7.4)
	hunter.animate(dt,0)
	far.animate(dt,0)
	game.view.update_display(player,dt)

func _physics_process(dt: float):
	if game.active and not game.view.overlay.visible:
		elapsed += dt
		game.station.advance(dt)
		pose(dt)

func _input(event: InputEvent):
	if event is InputEventKey and event.pressed and not event.echo and game.active:
		match event.keycode:
			KEY_LEFT,KEY_RIGHT: shot = wrapi(shot+(1 if event.keycode==KEY_RIGHT else -1),0,VIEWS.size())
			KEY_SPACE: powered = not powered
			KEY_M: motion = not motion
			_: return
		frame()
