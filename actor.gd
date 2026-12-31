extends CharacterBody3D

const SKIN := Color("928976")
const DARK := Color("20252a")
const UNIFORM := Color("485f68")
const CROUCH := 512
const KICK := [0.85,0.61,1.85,0.4,1.36,1.62,0.93,1.12]
enum Species { HUNTER, SIPHON, WARDEN }
var species := Species.HUNTER
var stamina := 4.0
var recovery := 0.0
var slide_left := 0.0
var slide_dir := Vector3.ZERO
var crouched := false
var sprinting := false
var exhausted := false
var eye := 1.57
var collider := CollisionShape3D.new()
const JUMP := 128
const KNIFE := 256
const SWING := 0.6
const IMPACT := SWING*0.68
var blade_time := 0.0
var blade_mesh: Node3D
const REFILL_PRICE := 250
const GUNS = [
	# Display name, damage per pellet, magazine, fire interval, reload time, pellets, reserve capacity
	["Pip-9",42,12,0.25,1.2,1,60],
	["Bandrunner",34,32,0.095,1.6,1,160],
	["Hatchjaw",32,8,0.68,2.0,8,32],
	["Chattercoil",28,42,0.068,1.55,1,210],
	["Fartrace",138,14,0.32,1.85,1,42],
	["Sunmaul",40,12,0.48,1.9,9,24],
	["Gridhammer",51,72,0.101,2.45,1,216],
	["Null Choir",88,40,0.09,1.7,1,120]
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
const EMPTY := -1
var slot := 0
var guns := [0,EMPTY]
var magazines := [GUNS[0][2],0]
var reserves := [GUNS[0][6],0]
var tiers := [0,0]
var weapon: int:
	get: return guns[slot]
var tier: int:
	get: return tiers[slot]
var offer := 0
var quality := 0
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

func roll(exclude := EMPTY):
	var r := randi_range(1,100)
	quality = 0 if r<=40 else 1 if r<=70 else 2 if r<=88 else 3 if r<=97 else 4
	# A paid roll always reveals a different gun. Round starts draw from the full pool.
	offer = randi_range(1,GUNS.size()-1-int(exclude!=EMPTY))
	if exclude!=EMPTY and offer>=exclude:
		offer += 1

func wall_slot(which: int) -> int:
	if which<0 or which>1:
		return EMPTY
	return slot if weapon==which+1 else guns.find(which+1)

func buy(which: int):
	if which < 0 or which > 2:
		return
	var owned := wall_slot(which)
	if owned!=EMPTY:
		_refill_slot(owned)
		return
	var cost: int = [650,800,950][which]
	if points < cost:
		return
	points -= cost
	if guns[1]==EMPTY:
		slot = 1
	guns[slot] = offer if which == 2 else which+1
	tiers[slot] = quality if which == 2 else 0
	magazines[slot] = GUNS[weapon][2]
	reserves[slot] = max_reserve()
	reload_time = 0
	cooldown = 0.25
	if which == 2:
		roll(weapon)

func max_reserve() -> int:
	return GUNS[weapon][6]

func refill() -> bool:
	return _refill_slot(slot)

func _refill_slot(index: int) -> bool:
	var capacity: int = GUNS[guns[index]][6]
	if points<REFILL_PRICE or reserves[index]>=capacity:
		return false
	points -= REFILL_PRICE
	reserves[index] = capacity
	return true

func swap_guns():
	if guns[1-slot]==EMPTY:
		return
	slot = 1-slot
	cooldown = 0.24
	reload_time = 0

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
	var capsule := CapsuleShape3D.new()
	capsule.radius = 0.34
	capsule.height = 1.85
	collider.shape = capsule
	collider.position.y = 0.925
	add_child(collider)
	add_child(model)
	if enemy:
		make_hunter()
		return
	var cloth := UNIFORM
	var shell := DARK
	var glow := Color.CYAN
	part(model,Vector3(0,1.15,0),Vector3(0.56,0.76,0.39),cloth,true)
	part(model,Vector3(0,0.87,0),Vector3(0.49,0.17,0.35),DARK)
	part(model,Vector3(0,1.62,-0.05),Vector3(0.35,0.44,0.36),shell,true)
	part(model,Vector3(0,1.41,-0.05),Vector3(0.42,0.12,0.38),DARK,true)
	part(model,Vector3(0,1.72,0.014),Vector3(0.39,0.29,0.4),cloth,true)
	part(model,Vector3(0,1.63,-0.22),Vector3(0.32,0.08,0.03),glow)
	blade_mesh = part(model,Vector3(0.25,1.31,-0.83),Vector3(0.045,0.047,0.39),Color.CYAN,true)
	blade_mesh.hide()
	part(model,Vector3(0.2,1.32,-0.52),Vector3(0.12,0.14,0.76),DARK)
	for side in [-1,1]:
		var s := float(side)
		part(model,Vector3(0.153*s,0.89,-0.175),Vector3(0.12,0.151,0.09),shell)
		part(model,Vector3(0.28*s,1.38,0),Vector3(0.29,0.24,0.38),shell,true)
		for j in 3:
			part(model,Vector3(0.13*s,1.12+j*0.102,-0.146),Vector3(0.255,0.082,0.158),shell,true).rotation.z = 0.23*s
		var arm := Node3D.new()
		model.add_child(arm)
		arms.append(arm)
		arm.position = Vector3(0.3*s,1.33,0)
		part(arm,Vector3(0,0,-0.18),Vector3(0.176,0.204,0.45),cloth,true)
		part(arm,Vector3(0,0,-0.48),Vector3(0.17,0.17,0.358),shell,true)
		part(arm,Vector3(0,0,-0.58),Vector3(0.144,0.145,0.042),glow,true)
		part(arm,Vector3(0,0,-0.665),Vector3(0.145,0.15,0.208),cloth,true)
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
	if enemy:
		var pulse := sin(Time.get_ticks_msec()*0.004 + get_instance_id()%13)
		skull.rotation.z = pulse*0.08
		skull.rotation.y = 0.075*sin(step*0.44)
		model.rotation.z = sin(step)*0.048
		for i in 2:
			mandibles[i].rotation.z = (1 if i else -1)*(0.12+0.09*pulse)
			arms[i].rotation.y = 0.13*sin(step+i*PI)
	for i in 2:
		legs[i].rotation.x = sin(step) * minf(speed*0.14,0.53) * (1 if i else -1)
		arms[i].rotation.x = -0.22+0.26*sin(step+i*PI) if enemy else -0.13
	if not enemy:
		model.scale.y = (eye+0.28)/1.85
		blade_mesh.visible = blade_time>0 and hp>0
		blade_mesh.position.x = lerpf(-0.27,0.39,smoothstep(0.28,0.52,blade_time))
		arms[1].rotation.y = 0.67*sin(PI*blade_time/SWING) if blade_mesh.visible else 0.0
	model.rotation.x = -1.3 if hp <= 0 else (-0.115 if enemy else 0.0)
	model.position.y = 0.14 if hp <= 0 else absf(sin(step))*0.035

func walk(dt: float):
	var dir := basis * Vector3(move.x,0,move.y)
	var low := bool(buttons & CROUCH)
	slide_left = maxf(0,slide_left-dt)
	if hp<=0:
		slide_left = 0
	if low and not crouched and sprinting and is_on_floor() and stamina>=0.6 and dir.length()>0.5 and hp>0:
		slide_dir = dir.normalized()
		slide_left = 0.56
		stamina -= 0.6
		recovery = 0.85
	crouched = low or slide_left>0
	if stamina>=1.0:
		exhausted = false
	sprinting = hp>0 and not crouched and not exhausted and stamina>0 and bool(buttons & 2) and dir.length()>0.5
	if sprinting:
		stamina = maxf(0,stamina-dt)
		recovery = 0.85
	else:
		recovery = maxf(0,recovery-dt)
		if recovery<=0:
			stamina = minf(4,stamina+dt*1.2)
	if stamina<=0:
		exhausted = true
	eye = move_toward(eye,0.79 if slide_left>0 else (1.02 if crouched else 1.57),dt*5)
	var height := eye+0.28
	if not is_equal_approx(collider.shape.height,height):
		collider.shape.height = height
		collider.position.y = height/2
	var speed := 5.9 if sprinting else (2.05 if crouched else 3.9)
	if slide_left>0:
		dir = slide_dir
		speed = 3.0+9.5*slide_left
	velocity.x = dir.x*speed if hp>0 else 0.0
	velocity.z = dir.z*speed if hp>0 else 0.0
	if is_on_floor() and hp>0 and buttons & JUMP and not crouched:
		velocity.y = 6.7
	else:
		velocity.y = -1.0 if is_on_floor() else velocity.y-24*dt
	move_and_slide()

func pack() -> Array:
	return [position,rotation.y,hp,points,kills,slot,guns,magazines,tiers,offer,quality,shots,hit,reload_time,hurt,patches,patch_time,blade_time,stamina,eye,slide_left,slide_dir,recovery,exhausted,crouched,sprinting,reserves]

func unpack(s: Array):
	target = s[0]
	hp = s[2]
	points = s[3]
	kills = s[4]
	slot = s[5]
	guns = s[6]
	magazines = s[7]
	tiers = s[8]
	offer = s[9]
	quality = s[10]
	shots = s[11]
	hit = s[12]
	reload_time = s[13]
	hurt = s[14]
	patches = s[15]
	patch_time = s[16]
	blade_time = s[17]
	stamina = s[18]
	eye = s[19]
	slide_left = s[20]
	slide_dir = s[21]
	recovery = s[22]
	exhausted = s[23]
	crouched = s[24]
	sprinting = s[25]
	reserves = s[26]

var skull: Node3D
var mandibles: Array[Node3D] = []
const CARAPACE := Color("907f7b")
const JOINT := Color("342d37")
const IVORY := Color("cad1bc")
const CORONA := Color("ff6217")

# Each pair joins two cross-sections. Segment orientation follows the skeleton.
func spur(parent: Node3D, start: Vector3, end: Vector3, base: float, tip: float, tint: Color):
	var mesh := MeshInstance3D.new()
	var cone := CylinderMesh.new()
	cone.radial_segments = 8
	cone.top_radius = tip
	cone.bottom_radius = base
	cone.height = start.distance_to(end)
	mesh.mesh = cone
	mesh.material_override = materials[tint]
	mesh.position = (start+end)/2
	mesh.quaternion = Quaternion(Vector3.UP,start.direction_to(end))
	parent.add_child(mesh)

func make_hunter():
	var hide := StandardMaterial3D.new()
	hide.roughness = 0.33
	hide.metallic = 0.19
	hide.albedo_color = CARAPACE
	if ResourceLoader.exists("res://art/chitin.webp"):
		hide.albedo_texture = load("res://art/chitin.webp")
		hide.albedo_color = Color("dfd8cc")
	materials[CARAPACE] = hide
	var tendon := hide.duplicate() as StandardMaterial3D
	tendon.albedo_color = Color("725e65")
	tendon.roughness = 0.63
	tendon.metallic = 0.05
	materials[JOINT] = tendon
	var fang := StandardMaterial3D.new()
	fang.albedo_color = IVORY
	fang.roughness = 0.45
	materials[IVORY] = fang
	# Tapered abdomen, rib plates and recessed bioluminescent sternum.
	part(model,Vector3(0,1.05,0.05),Vector3(0.39,0.65,0.32),JOINT,true)
	part(model,Vector3(0,1.34,0.075),Vector3(0.62,0.49,0.44),CARAPACE,true)
	part(model,Vector3(0,1.25,-0.139),Vector3(0.081,0.31,0.075),CORONA,true)
	part(model,Vector3(0,0.875,0.069),Vector3(0.46,0.32,0.36),CARAPACE,true)
	for k in 6:
		spur(model,Vector3(0,1.14+k*0.075,0.17),Vector3(0,1.21+k*0.097,0.34+k*0.033),0.067,0.002,CARAPACE)
	skull = Node3D.new()
	model.add_child(skull)
	skull.position = Vector3(0,1.59,-0.102)
	part(skull,Vector3(0,0.061,0.051),Vector3(0.362,0.355,0.49),JOINT,true)
	part(skull,Vector3(0,0.135,0.12),Vector3(0.361,0.231,0.557),CARAPACE,true).rotation.x = -0.29
	part(skull,Vector3(0,-0.039,-0.139),Vector3(0.165,0.158,0.105),Color("240b0f"),true)
	for side in [-1.0,1.0]:
		var s := float(side)
		for k in 5:
			var rib := part(model,Vector3(s*(0.082+0.017*k),0.96+k*0.097,-0.083),Vector3(0.176+k*0.027,0.106+k*0.011,0.146),CARAPACE,true)
			rib.rotation.z = s*0.39
			rib.rotation.y = -s*0.35
		part(model,Vector3(0.307*s,1.399,0.025),Vector3(0.293,0.265,0.352),CARAPACE,true)
		for k in 3:
			var base := Vector3((0.17+0.086*k)*s,1.46-k*0.048,0.09)
			var bend := base+Vector3(s*(0.088+k*0.048),0.178-k*0.034,0.104)
			spur(model,base,bend,0.097,0.053,CARAPACE)
			spur(model,bend,bend+Vector3(s*0.053,0.189-k*0.036,0.155),0.054,0.001,CARAPACE)
		spur(skull,Vector3(0.056*s,0.15,-0.1),Vector3(0.203*s,0.247,0.145),0.104,0.017,CARAPACE)
		spur(skull,Vector3(0.103*s,0.158,-0.09),Vector3(0.082*s,0.069,-0.256),0.082,0.011,CARAPACE)
		spur(skull,Vector3(0.032*s,0.024,-0.189),Vector3(0.044*s,-0.073,-0.236),0.027,0.002,IVORY)
		# Twin eye clusters under hooked brow shields.
		part(skull,Vector3(0.107*s,0.11,-0.107),Vector3(0.195,0.112,0.271),CARAPACE,true).rotation.z = s*0.32
		part(skull,Vector3(0.087*s,0.047,-0.18),Vector3(0.112,0.049,0.058),CORONA,true).rotation.z = s*0.31
		part(skull,Vector3(0.151*s,0.057,-0.137),Vector3(0.039,0.035,0.04),CORONA,true)
		var jaw := Node3D.new()
		skull.add_child(jaw)
		mandibles.append(jaw)
		jaw.position = Vector3(0.134*s,0.006,-0.126)
		spur(jaw,Vector3.ZERO,Vector3(0.012*s,-0.108,-0.061),0.065,0.043,CARAPACE)
		spur(jaw,Vector3(0.012*s,-0.108,-0.061),Vector3(-0.087*s,-0.165,-0.171),0.043,0.001,IVORY)
		for k in 3:
			var tooth := Vector3(s*(0.013+0.023*k),0.005,-0.194)
			spur(skull,tooth,tooth+Vector3(0,-0.046-0.007*k,-0.019),0.012,0.001,IVORY)
		var arm := Node3D.new()
		model.add_child(arm)
		arms.append(arm)
		arm.position = Vector3(0.31*s,1.34,-0.015)
		var elbow := Vector3(0.13*s,-0.238,-0.224)
		var palm := Vector3(0.015*s,-0.018,-0.57)
		spur(arm,Vector3.ZERO,elbow,0.106,0.068,JOINT)
		for j in 3:
			var upper := elbow*(0.16+j*0.21)
			spur(arm,upper+Vector3(0.024*s,0,-0.01),upper+elbow*0.34,0.117-0.01*j,0.094-0.008*j,CARAPACE)
		part(arm,elbow,Vector3(0.193,0.21,0.203),JOINT,true)
		spur(arm,elbow+Vector3(0.076*s,0,0),palm+Vector3(0.047*s,0.03,0),0.06,0.019,CARAPACE)
		spur(arm,elbow,palm,0.112,0.067,CARAPACE)
		spur(arm,elbow,elbow+Vector3(0.15*s,-0.035,0.195),0.078,0.002,CARAPACE)
		part(arm,palm,Vector3(0.179,0.143,0.204),JOINT,true)
		for j in [-1,0,1]:
			var knuckle := palm+Vector3(j*0.045,0.01,-0.056)
			var hook := knuckle+Vector3(j*0.028,0.067,-0.119)
			spur(arm,knuckle,hook,0.026,0.021,CARAPACE)
			spur(arm,hook,hook+Vector3(-j*0.011,-0.115,-0.066),0.021,0.001,IVORY)
		var leg := Node3D.new()
		legs.append(leg)
		model.add_child(leg)
		leg.position = Vector3(0.141*s,0.848,0.069)
		var knee := Vector3(0.05*s,-0.333,-0.185)
		var hock := Vector3(0.025*s,-0.633,0.103)
		var heel := Vector3(0.015*s,-0.765,-0.03)
		spur(leg,Vector3.ZERO,knee,0.129,0.093,JOINT)
		for j in 3:
			var upper := knee*(0.16+j*0.2)
			spur(leg,upper+Vector3(0.028*s,0,-0.02),upper+knee*0.39,0.135-j*0.009,0.094,CARAPACE)
		spur(leg,knee,hock,0.104,0.061,CARAPACE)
		spur(leg,hock,heel,0.059,0.081,JOINT)
		part(leg,knee,Vector3(0.2,0.225,0.201),CARAPACE,true)
		for j in [-1,0,1]:
			spur(leg,heel,heel+Vector3(j*0.084,-0.045,-0.229),0.058,0.008,CARAPACE)

func specialize(kind: int):
	species = kind
	if kind==Species.HUNTER:
		return
	var heavy := kind==Species.WARDEN
	var tint := Color("ff48bf") if heavy else Color("48faff")
	materials[CORONA].albedo_color = tint
	materials[CORONA].emission = tint
	materials[CARAPACE].albedo_color = Color("836798") if heavy else Color("69adb7")
	for side in [-1,1]:
		for j in 3:
			var base := Vector3(side*0.23,1.45-j*0.14,0.12)
			var end := base+Vector3(side*(0.49-j*0.08),0.54-j*0.14,0.24)
			if heavy:
				spur(model,base,end,0.21,0.026,CARAPACE)
				part(model,base+Vector3(side*0.18,0.06,-0.18),Vector3(0.24,0.09,0.13),CORONA,true)
			else:
				spur(model,base,end,0.062,0.015,JOINT)
				spur(model,end,end+Vector3(-side*0.12,0.34,0.19),0.034,0.002,CORONA)
