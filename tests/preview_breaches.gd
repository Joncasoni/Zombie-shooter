extends Node
# F6 inspection. Cycle the five breaches at half speed without running combat.
var game
var clock := 0.0
var kind := 0
var player

func _ready():
	game = preload("res://main.tscn").instantiate()
	add_child(game)
	game.begin("solo")
	game.set_physics_process(false)
	game.station.set_power(true)
	game.station.advance(2.0)
	game.countdown = 0
	player = game.players[1]
	player.position = Vector3(-8,0.04,-1.25)
	player.pitch = -0.1
	reset_vent()

func reset_vent():
	for z in game.infected.values():
		z.queue_free()
	game.infected.clear()
	game.spawn_delay = 30
	game.seals[0] = 0
	game.pressure[0] = 0.68
	game.wave = [1,5,5,10,20][kind]
	game.oracle_pending = kind==4
	game.elite_budget = [0,1,2,0,0][kind]
	clock = 0

func _input(event: InputEvent):
	if event is InputEventKey and event.pressed and not event.echo:
		if event.keycode in [KEY_RIGHT,KEY_LEFT]:
			kind = wrapi(kind+(1 if event.keycode==KEY_RIGHT else -1),0,5)
			reset_vent()
		elif event.keycode==KEY_SPACE:
			reset_vent()

func _physics_process(dt: float):
	advance(dt*0.5)

func advance(dt: float):
	clock += dt
	game.station.show_vents(game.seals,game.pressure,dt)
	game.breaches(dt,[player])
	for z in game.infected.values():
		z.position.z += dt*1.38
		z.position.y = move_toward(z.position.y,0.04,dt*2)
		z.animate(dt,1.38)
	game.view.update_display(player,dt)
	if clock>=1.85:
		kind = (kind+1)%5
		reset_vent()
