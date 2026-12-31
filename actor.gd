extends CharacterBody3D

const SKIN := Color("928976")
const DARK := Color("20252a")
const UNIFORM := Color("485f68")
const GUNS = [
	# Display name, damage per pellet, magazine, fire interval, reload time, pellets
	["Kestrel 9",42,12,0.25,1.2,1],
	["Vesper 31",34,32,0.095,1.6,1],
	["Kiln 8",32,8,0.68,2.0,8],
	["Marrow SMG",28,42,0.068,1.55,1],
	["Meridian DMR",138,14,0.32,1.85,1],
	["Furnace 12",40,12,0.48,1.9,9],
	["Halcyon LMG",51,72,0.101,2.45,1],
	["Stormglass",88,40,0.09,1.7,1]
]
const TIERS = ["Common","Uncommon","Rare","Epic","Legendary"]
const TINTS = [Color("cbc5bb"),Color("61df8f"),Color("54c9ff"),Color("cb8fff"),Color("ffaf35")]
var hp := 100
var points := 500
var kills := 0
var weapon := 0
var secondary := 0
var magazines := [12,0]
var tier := 0
var offer := 0
var quality := 0
var sold := false
var shots := 0
var hit := 0
var cooldown := 0.0
var reload_time := 0.0
var hurt := 0.0
var pitch := 0.0
var move := Vector2.ZERO
var buttons := 0
var last_action := 0
var target := Vector3.ZERO
var path := PackedVector3Array()
var path_time := 0.0
var step := 0.0
var model := Node3D.new()
var legs: Array[MeshInstance3D] = []
var enemy := false
var materials := {}

func roll():
	var r := randi_range(1,100)
	quality = 0 if r<=40 else 1 if r<=70 else 2 if r<=88 else 3 if r<=97 else 4
	offer = randi_range(1,7)
	sold = false

func buy(which: int):
	if which < 0 or which > 2 or (which == 2 and sold):
		return
	var cost: int = [650,800,950][which]
	if points < cost:
		return
	points -= cost
	if which == 2:
		sold = true
	secondary = offer if which == 2 else which+1
	tier = quality if which == 2 else 0
	weapon = secondary
	magazines[1] = GUNS[weapon][2]
	reload_time = 0
	cooldown = 0.25

func part(parent: Node3D, pos: Vector3, size: Vector3, color: Color, rounded := false) -> MeshInstance3D:
	var m := MeshInstance3D.new()
	m.mesh = SphereMesh.new() if rounded else BoxMesh.new()
	if rounded:
		m.mesh.radial_segments = 12
		m.mesh.rings = 7
		size.y *= 0.5
	m.scale = size
	m.position = pos
	if not materials.has(color):
		var mat := StandardMaterial3D.new()
		mat.albedo_color = color
		mat.roughness = 0.58
		if color.r > 0.92 or color.b > 0.94:
			mat.emission_enabled = true
			mat.emission = color
		materials[color] = mat
	m.material_override = materials[color]
	parent.add_child(m)
	return m

func setup(undead: bool):
	enemy = undead
	collision_layer = 4 if enemy else 2
	collision_mask = 1
	floor_max_angle = deg_to_rad(44)
	floor_snap_length = 0.48
	floor_constant_speed = true
	var collider := CollisionShape3D.new()
	var capsule := CapsuleShape3D.new()
	capsule.radius = 0.34
	capsule.height = 1.85
	collider.shape = capsule
	collider.position.y = 0.925
	add_child(collider)
	add_child(model)
	var cloth := Color("634338") if enemy else UNIFORM
	part(model,Vector3(0,1.15,0),Vector3(0.59,0.79,0.38),cloth,true)
	part(model,Vector3(0,0.87,0),Vector3(0.49,0.17,0.35),DARK)
	part(model,Vector3(0,1.63,-0.05),Vector3(0.34,0.43,0.35),SKIN if enemy else DARK,true)
	if not enemy:
		part(model,Vector3(0,1.77,-0.03),Vector3(0.43,0.25,0.44),UNIFORM,true)
		part(model,Vector3(0,1.63,-0.22),Vector3(0.32,0.08,0.03),Color.CYAN)
		part(model,Vector3(0.2,1.32,-0.52),Vector3(0.12,0.14,0.76),DARK)
	else:
		part(model,Vector3(0,1.55,-0.212),Vector3(0.13,0.065,0.025),DARK)
	for side in [-1,1]:
		if enemy:
			part(model,Vector3(side*0.069,1.66,-0.213),Vector3(0.058,0.034,0.037),Color.ORANGE,true)
		var arm := part(model,Vector3(0.3*side,1.33,-0.26),Vector3(0.17,0.2,0.78),cloth,true)
		arm.rotation.x = 0.17 if enemy else -0.2
		part(model,Vector3(0.3*side,1.34 if enemy else 1.23,-0.64),Vector3(0.14,0.16,0.22),SKIN if enemy else DARK,true)
		legs.append(part(model,Vector3(side*0.134,0.45,0),Vector3(0.224,0.85,0.268),DARK,true))
		part(model,Vector3(side*0.134,0.09,-0.044),Vector3(0.22,0.18,0.36),DARK,true)

func animate(dt: float, speed: float):
	step += dt * speed * 3.4
	for i in 2:
		legs[i].rotation.x = sin(step) * minf(speed*0.14,0.53) * (1 if i else -1)
	model.rotation.x = -1.3 if hp <= 0 else (-0.12 if enemy else 0.0)
	model.position.y = 0.14 if hp <= 0 else absf(sin(step))*0.035

func walk(dt: float):
	var dir := basis * Vector3(move.x,0,move.y)
	var speed := 5.9 if buttons & 2 else 3.9
	velocity.x = dir.x*speed if hp>0 else 0.0
	velocity.z = dir.z*speed if hp>0 else 0.0
	velocity.y = -1.0 if is_on_floor() else velocity.y-24*dt
	move_and_slide()

func pack() -> Array:
	return [position,rotation.y,hp,points,kills,weapon,secondary,magazines,tier,offer,quality,sold,shots,hit,reload_time,hurt]

func unpack(s: Array):
	target = s[0]
	hp = s[2]
	points = s[3]
	kills = s[4]
	weapon = s[5]
	secondary = s[6]
	magazines = s[7]
	tier = s[8]
	offer = s[9]
	quality = s[10]
	sold = s[11]
	shots = s[12]
	hit = s[13]
	reload_time = s[14]
	hurt = s[15]
