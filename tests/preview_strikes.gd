extends Node
# F6 inspection scene. Detached actors never enter the host's live enemy list.
var game
var lineup := []
var clock := 0.0

func _ready():
	game = preload("res://main.tscn").instantiate()
	add_child(game)
	game.begin("solo")
	game.station.set_power(true)
	game.countdown = 0
	game.spawn_delay = 3600
	var player = game.players[1]
	player.position = Vector3(0,0.04,3.6)
	player.pitch = -0.12
	for kind in 3:
		var alien = game.spawn_at(Vector3.ZERO,true)
		alien.specialize(kind)
		alien.rotation.y = PI-(kind-1)*0.34
		alien.collision_layer = 0
		lineup.append(alien)

func _physics_process(dt: float):
	if not game.active:
		for alien in lineup:
			alien.queue_free()
		set_physics_process(false)
		return
	if game.view.overlay.visible:
		return
	clock = fmod(clock+dt,4.4)
	for i in 3:
		var alien = lineup[i]
		var progress := minf(clock/1.4,1.0)-smoothstep(3.0,4.4,clock)
		alien.position = Vector3((i-1)*2.04,0,-2.5+progress*2.5)
		alien.cooldown = 0.0
		if clock>=1.4:
			var remaining := 1.95-clock
			alien.cooldown = maxf(0,alien.STRIKE_INTERVAL+remaining)
			if i!=0 and remaining>0:
				alien.cooldown = remaining
		alien.animate(dt,0)
