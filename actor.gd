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
var points := 0
var earned := 0
var scored := []
var patches := 0
var patching := -1
var patch_time := 0.0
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
var legs: Array[Node3D] = []
var enemy := false
var arms := []
var materials := {}

func award(value: int):
	earned += value
	points += value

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
	var cloth := Color("4e4755") if enemy else UNIFORM
	var shell := Color("292c3e") if enemy else DARK
	var glow := Color("ff640a") if enemy else Color.CYAN
	part(model,Vector3(0,1.15,0),Vector3(0.56,0.76,0.39),cloth,true)
	part(model,Vector3(0,0.87,0),Vector3(0.49,0.17,0.35),DARK)
	part(model,Vector3(0,1.62,-0.05),Vector3(0.35,0.44,0.36),shell,true)
	part(model,Vector3(0,1.41,-0.05),Vector3(0.42,0.12,0.38),DARK,true)
	part(model,Vector3(0,1.72,0.014),Vector3(0.39,0.29,0.54 if enemy else 0.4),cloth,true)
	if not enemy:
		part(model,Vector3(0,1.63,-0.22),Vector3(0.32,0.08,0.03),glow)
		part(model,Vector3(0.2,1.32,-0.52),Vector3(0.12,0.14,0.76),DARK)
	else:
		part(model,Vector3(0,1.18,-0.19),Vector3(0.069,0.37,0.04),glow,true)
		part(model,Vector3(0,1.55,-0.225),Vector3(0.09,0.1,0.04),glow,true)
	for side in [-1,1]:
		var s := float(side)
		part(model,Vector3(0.153*s,0.89,-0.175),Vector3(0.12,0.151,0.09),shell)
		part(model,Vector3(0.28*s,1.38,0),Vector3(0.29,0.24,0.38),shell,true)
		for j in 3:
			part(model,Vector3(0.13*s,1.12+j*0.102,-0.146),Vector3(0.255,0.082,0.158),shell,true).rotation.z = 0.23*s
		if enemy:
			part(model,Vector3(0.083*s,1.665,-0.219),Vector3(0.13,0.043,0.043),glow,true).rotation.z = s*0.26
			part(model,Vector3(0.111*s,1.55,-0.212),Vector3(0.084,0.256,0.112),cloth,true).rotation.z = -0.37*s
			for j in 3:
				var thorn := part(model,Vector3((0.19+0.09*j)*s,1.56-0.046*j,0.084),Vector3(0.085,0.45-0.049*j,0.129),shell,true)
				thorn.rotation.z = -s*(0.34+0.21*j)
		var arm := Node3D.new()
		model.add_child(arm)
		arms.append(arm)
		arm.position = Vector3(0.3*s,1.33,0)
		part(arm,Vector3(0,0,-0.18),Vector3(0.176,0.204,0.45),cloth,true)
		part(arm,Vector3(0,0,-0.48),Vector3(0.17,0.17,0.358),shell,true)
		part(arm,Vector3(0,0,-0.58),Vector3(0.144,0.145,0.042),glow,true)
		part(arm,Vector3(0,0,-0.665),Vector3(0.145,0.15,0.208),cloth,true)
		if enemy:
			for j in 3:
				part(arm,Vector3((j-1)*0.047,0,-0.8),Vector3(0.033,0.057,0.21),shell,true).rotation.x = -0.44
		var leg := Node3D.new()
		model.add_child(leg)
		leg.position = Vector3(side*0.134,0.83,0)
		legs.append(leg)
		part(leg,Vector3(0,-0.21,0),Vector3(0.249,0.48,0.29),DARK,true)
		part(leg,Vector3(0,-0.57,0),Vector3(0.204,0.47,0.246),cloth,true)
		part(leg,Vector3(0,-0.4,-0.103),Vector3(0.186,0.21,0.144),shell,true)
		part(leg,Vector3(0,-0.74,-0.046),Vector3(0.22,0.18,0.36),DARK,true)

func animate(dt: float, speed: float):
	step += dt * speed * 3.4
	for i in 2:
		legs[i].rotation.x = sin(step) * minf(speed*0.14,0.53) * (1 if i else -1)
		arms[i].rotation.x = -0.22+0.26*sin(step+i*PI) if enemy else -0.13
	model.rotation.x = -1.3 if hp <= 0 else (-0.115 if enemy else 0.0)
	model.position.y = 0.14 if hp <= 0 else absf(sin(step))*0.035

func walk(dt: float):
	var dir := basis * Vector3(move.x,0,move.y)
	var speed := 5.9 if buttons & 2 else 3.9
	velocity.x = dir.x*speed if hp>0 else 0.0
	velocity.z = dir.z*speed if hp>0 else 0.0
	velocity.y = -1.0 if is_on_floor() else velocity.y-24*dt
	move_and_slide()

func pack() -> Array:
	return [position,rotation.y,hp,points,kills,weapon,secondary,magazines,tier,offer,quality,sold,shots,hit,reload_time,hurt,patches,patch_time]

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
	patches = s[16]
	patch_time = s[17]
