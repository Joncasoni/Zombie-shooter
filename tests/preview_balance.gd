extends Node
# F6 loops a staged pursuit and sting. Use detached rigs so the player is safe.
var game
var lineup := []
var clock := 0.0
var rush := false

func _ready():
	game = preload("res://main.tscn").instantiate()
	add_child(game)
	game.begin("solo")
	game.set_physics_process(false)
	game.station.set_power(true)
	game.countdown = 0
	var player = game.players[1]
	player.position = Vector3(0,0.04,3.6)
	player.pitch = -0.15
	player.model.visible = false
	for i in 3:
		var alien = game.spawn_at(Vector3.ZERO,true)
		alien.collision_layer = 0
		lineup.append(alien)
	reset_wave()

func reset_wave():
	for i in 3:
		lineup[i].specialize(3 if rush else [1,0,2][i])
		lineup[i].hp = 100

func _physics_process(dt: float):
	if not game.active or game.view.overlay.visible:
		return
	clock += dt
	if clock>=4.0:
		clock -= 4.0
		rush = not rush
		reset_wave()
	for i in 3:
		var z = lineup[i]
		var t := clock-absf(i-1)*0.24-i*0.09
		var run := 1.65 if rush else 2.26
		var p := clampf(t/run,0,1)
		var side := float(i-1)
		z.position = Vector3(side*1.94+0.94*sin(p*TAU),0,lerpf(-6.5 if rush else -4.6,0.28,p)-absf(side)*0.48)
		z.rotation.y = PI+lerpf(atan(0.93*cos(p*TAU)),side*0.34,smoothstep(0.8,1,p))
		var windup := 0.48 if rush else (0.55 if i==1 else 0.42)
		var left := run+windup-t
		z.cooldown = 0.0
		if t>=run:
			z.cooldown = left if left>0 and not rush and i!=1 else maxf(0,z.STRIKE_INTERVAL+left)
		z.animate(dt,0)
	game.view.update_display(game.players[1],dt)
