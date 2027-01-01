extends Node3D

const MODEL := preload("res://art/armory/capacitor.glb")
const RADIUS := 4.5
const FUSE := 1.35
const COLOR := Color("48dfff")
static var kit := preload("res://station_kit.gd").new()
var flights := {}
var serial := 0

func _init():
	name = "Cyber"

func reset():
	flights.clear()
	for child in get_children():
		child.queue_free()

func launch(player):
	serial += 1
	var origin: Vector3 = player.position+Vector3.UP*player.eye
	var velocity: Vector3 = -player.basis.z.rotated(player.basis.x,player.pitch)*15.0+Vector3.UP*2.0
	var id: int = get_parent().players.find_key(player)
	spawn(serial,id,origin,velocity)
	if multiplayer.get_peers().size():
		spawn.rpc(serial,id,origin,velocity)

@rpc("authority","call_remote","reliable")
func spawn(number: int, id: int, origin: Vector3, velocity: Vector3):
	if not get_parent().active:
		return
	var body := kit.mount(self,MODEL,origin,COLOR)
	body.hide()
	flights[number] = {"body":body,"player":id,"velocity":velocity,"age":0.0}

func advance(game,dt: float):
	for number in flights.keys():
		var flight: Dictionary = flights[number]
		var body: MeshInstance3D = flight.body
		var start := body.position
		flight.age += dt
		flight.velocity.y -= 16.0*dt
		var end: Vector3 = start+flight.velocity*dt
		body.rotation.x += dt*10.0
		body.visible = flight.age>0.035
		# Guests animate the arc. Only the host resolves the impact and damage.
		if not multiplayer.is_server():
			body.position = end
			if flight.age>FUSE+0.5:
				body.hide()
			continue
		var ray := PhysicsRayQueryParameters3D.create(start,end,1|4)
		ray.hit_from_inside = true
		var hit := get_world_3d().direct_space_state.intersect_ray(ray)
		if hit.is_empty() and flight.age<FUSE:
			body.position = end
			continue
		var center: Vector3 = end if hit.is_empty() else hit.position+hit.normal*0.07
		var player = game.players.get(flight.player)
		if player:
			damage(game,player,center)
		burst(number,center)
		if multiplayer.get_peers().size():
			burst.rpc(number,center)

func damage(game,player,center: Vector3):
	for alien in game.infected.values():
		var chest: Vector3 = alien.position+Vector3.UP
		var distance := center.distance_to(chest)
		if distance>RADIUS or alien.hp<=0:
			continue
		var ray := PhysicsRayQueryParameters3D.create(center,chest,1)
		if not get_world_3d().direct_space_state.intersect_ray(ray).is_empty():
			continue
		alien.hp -= roundi(lerpf(440,100,smoothstep(1.4,RADIUS,distance)))
		player.hit += 1
		player.award(10)
		game.resolve_kill(player,alien,chest-center)

@rpc("authority","call_remote","reliable")
func burst(number: int, center: Vector3):
	if flights.has(number):
		flights[number].body.queue_free()
		flights.erase(number)
	if not get_parent().active:
		return
	var feedback = get_parent().feedback
	feedback.flash(center,COLOR)
	feedback.play(feedback.BOLT,center,-7.0,0.58)
	var shell := kit.mount(self,MODEL,center,COLOR,"Slide")
	var material := ShaderMaterial.new()
	material.shader = preload("res://discharge.gdshader")
	shell.material_override = material
	shell.scale = Vector3.ONE*0.1
	var tween := shell.create_tween().set_parallel()
	tween.tween_property(shell,"scale",Vector3.ONE*RADIUS,0.32).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	tween.tween_method(func(t: float): material.set_shader_parameter("age",t),0.0,1.0,0.42)
	tween.chain().tween_callback(shell.queue_free)
