extends CharacterBody3D

const SKIN := Color("928976")
const DARK := Color("20252a")
const UNIFORM := Color("485f68")
const CROUCH := 512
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
var held_gun: Node3D
var sword_hilt: Node3D
var infinite_time := 0.0
var max_ammo_notice := 0.0
var sword_time := 0.0
var refills := 0

func refill_price() -> int:
	return 250+100*refills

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
# Indexed by gun ID. The starter never enters the vending pool.
enum Rarity { COMMON, UNCOMMON, RARE, EPIC, LEGENDARY }
const RARITY = [Rarity.COMMON, Rarity.COMMON, Rarity.UNCOMMON, Rarity.UNCOMMON,
	Rarity.RARE, Rarity.EPIC, Rarity.EPIC, Rarity.LEGENDARY]
const OFFER_WEIGHT = [30,18,13,9,3]
const TIERS = ["Common","Uncommon","Rare","Epic","Legendary"]
const TINTS = [Color("cbc5bb"),Color("61df8f"),Color("54c9ff"),Color("cb8fff"),Color("ffaf35")]
const SHIELD_CAPACITY := 50
const SHIELD_DELAY := 4.0
const SHIELD_RATE := 10.0
var shield := -1 # A depleted emitter stays equipped at zero.
var shield_delay := 0.0
var shield_fraction := 0.0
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
var tiers: Array:
	get: return [RARITY[guns[0]], RARITY[guns[1]] if guns[1]!=EMPTY else 0]
var weapon: int:
	get: return guns[slot]
var tier: int:
	get: return RARITY[weapon]
var offer := 0
var quality: int:
	get: return RARITY[offer]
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

func take_hit(damage: int):
	var absorbed := clampi(shield,0,damage)
	if shield>=0:
		shield -= absorbed
		shield_delay = SHIELD_DELAY
		shield_fraction = 0.0
	hp = maxi(0,hp-(damage-absorbed))
	hurt = 3.4

func recharge(dt: float):
	if shield<0 or shield>=SHIELD_CAPACITY or hp<=0:
		return
	var charging := maxf(0.0,dt-shield_delay)
	shield_delay = maxf(0.0,shield_delay-dt)
	shield_fraction += SHIELD_RATE*charging
	var gained := floori(shield_fraction+0.00001)
	shield = mini(SHIELD_CAPACITY,shield+gained)
	shield_fraction -= gained

func award(value: int):
	earned += value
	points += value

static func pool_weight(exclude: int) -> int:
	var total := 0
	for gun in range(1,GUNS.size()):
		if gun!=exclude:
			total += OFFER_WEIGHT[RARITY[gun]]
	return total

static func gun_for_ticket(ticket: int, exclude: int) -> int:
	for gun in range(1,GUNS.size()):
		if gun==exclude:
			continue
		ticket -= OFFER_WEIGHT[RARITY[gun]]
		if ticket<0:
			return gun
	return EMPTY

func roll(exclude := EMPTY):
	# Paid rolls omit the last purchase. Round starts restore the full pool.
	offer = gun_for_ticket(randi_range(0,pool_weight(exclude)-1),exclude)

func wall_slot(which: int) -> int:
	if which<0 or which>1:
		return EMPTY
	return slot if weapon==which+1 else guns.find(which+1)

func buy(which: int):
	if which < 0 or which > 2:
		return
	var owned := wall_slot(which)
	if owned!=EMPTY:
		var capacity: int = GUNS[guns[owned]][6]
		var price := refill_price()
		if points>=price and reserves[owned]<capacity:
			points -= price
			refills += 1
			reserves[owned] = capacity
		return
	var cost: int = [650,800,950][which]
	if points < cost:
		return
	points -= cost
	if guns[1]==EMPTY:
		slot = 1
	guns[slot] = offer if which == 2 else which+1
	magazines[slot] = GUNS[weapon][2]
	reserves[slot] = max_reserve()
	reload_time = 0
	cooldown = 0.25
	if which == 2:
		roll(weapon)

func refill_loadout():
	for i in guns.size():
		if guns[i]!=EMPTY:
			magazines[i] = GUNS[guns[i]][2]
			reserves[i] = GUNS[guns[i]][6]
	reload_time = 0.0
	max_ammo_notice = 3.0

func max_reserve() -> int:
	return GUNS[weapon][6]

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
	make_operator()
	batch_parts(model)
	for limb in arms+legs:
		batch_parts(limb)

# Bake same-material rigid pieces together while leaving the joints articulated.
func batch_parts(root: Node3D):
	var groups := {}
	for node in root.get_children():
		if not node is MeshInstance3D or node==blade_mesh:
			continue
		var paint: Material = node.material_override
		if not groups.has(paint):
			var surface := SurfaceTool.new()
			surface.begin(Mesh.PRIMITIVE_TRIANGLES)
			groups[paint] = surface
		groups[paint].append_from(node.mesh,0,node.transform)
		node.free()
	for paint in groups:
		var baked := MeshInstance3D.new()
		baked.mesh = groups[paint].commit()
		baked.material_override = paint
		root.add_child(baked)

# A plate follows a stack of elliptical sections (height, half-width, depth,
# fore-aft offset). The front edge can be drawn down into a tapered keel.
func plate(parent: Node3D, pos: Vector3, sections: Array, tint: Color, keel:=0.0) -> MeshInstance3D:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var prev := PackedVector3Array()
	const N := 16
	for section in sections:
		var ring := PackedVector3Array()
		for i in N+1:
			var a := TAU*i/N
			var nose := maxf(cos(a),0)
			ring.append(Vector3(sin(a)*section[1], section[0]-keel*nose*nose, section[3]-cos(a)*section[2]))
		if not prev.is_empty():
			for i in N:
				for v in [prev[i],prev[i+1],ring[i],ring[i],prev[i+1],ring[i+1]]:
					st.set_uv(Vector2(v.x+0.4*v.z,v.y)*1.9)
					st.add_vertex(v)
		prev = ring
	st.generate_normals()
	st.index()
	var m := MeshInstance3D.new()
	m.mesh = st.commit()
	m.material_override = materials[tint]
	m.position = pos
	parent.add_child(m)
	return m

const ALLOY := Color("87928f")
const ENAMEL := Color("bd6734")
const VISOR := Color("081d24")
const STRIP := Color("73f9ff")

func make_operator():
	for c in [UNIFORM,DARK,ALLOY,ENAMEL,VISOR,STRIP]:
		var mat := StandardMaterial3D.new()
		mat.albedo_color = c
		mat.metallic = 0.54 if c in [VISOR,ALLOY] else 0.19
		mat.roughness = 0.15 if c==VISOR else 0.44
		if c in [DARK,UNIFORM,ALLOY,ENAMEL]:
			mat.albedo_texture = preload("res://art/cast.webp") if c in [DARK,UNIFORM] else preload("res://art/hull.webp")
			mat.uv1_triplanar = true
			mat.uv1_scale = Vector3.ONE * (3.2 if c in [DARK,UNIFORM] else 1.8)
			mat.albedo_color = {DARK:Color("485461"),UNIFORM:Color("72888d"),ALLOY:Color("b9bdb5"),ENAMEL:Color("ed8132")}[c]
			mat.roughness = 0.83 if c in [DARK,UNIFORM] else 0.37
		if c==STRIP:
			mat.emission_enabled = true
			mat.emission = c
			mat.emission_energy_multiplier = 2
		materials[c] = mat
	plate(model,Vector3.ZERO,[[0.75,0,0,0],[0.81,0.22,0.14,0],[1.07,0.19,0.145,0],[1.34,0.249,0.17,0],[1.45,0.182,0.124,0],[1.49,0,0,0]],DARK)
	for i in 3:
		plate(model,Vector3(0,0.99+i*0.076,0),[[-0.05,0.18,0.14,0],[0.018,0.21,0.17,-0.006],[0.039,0.20,0.16,0]],UNIFORM,0.025)
	plate(model,Vector3(0,1.33,0),[[-0.116,0.19,0.17,-0.024],[-0.085,0.237,0.202,-0.02],[0.069,0.244,0.196,0],[0.117,0.16,0.145,0]],ALLOY,0.042)
	plate(model,Vector3(0,1.452,0),[[-0.033,0.16,0.154,0],[0.018,0.181,0.18,0],[0.038,0.172,0.178,0]],UNIFORM)
	part(model,Vector3(0,1.24,0.186),Vector3(0.312,0.48,0.12),UNIFORM)
	for i in 5:
		part(model,Vector3(0,1.112+i*0.054,0.25),Vector3(0.089,0.022,0.02),STRIP)
	part(model,Vector3(0,1.31,-0.211),Vector3(0.13,0.075,0.032),DARK)
	part(model,Vector3(0,1.32,-0.231),Vector3(0.085,0.012,0.01),STRIP)
	# Sealed pressure helmet, curved face shield and inset light guides.
	var head := Vector3(0,1.639,-0.033)
	plate(model,head,[[-0.175,0.082,0.104,0],[-0.119,0.132,0.148,-0.021],[0.079,0.155,0.172,0],[0.166,0.11,0.122,0],[0.19,0,0,0]],DARK)
	plate(model,head,[[0.052,0.167,0.199,0],[0.124,0.149,0.174,0],[0.183,0.096,0.11,0],[0.195,0,0,0]],ALLOY,-0.01)
	plate(model,head,[[-0.043,0.154,0.183,-0.015],[0.05,0.16,0.19,-0.012],[0.066,0.157,0.182,-0.01]],VISOR,0.012)
	plate(model,head,[[0.006,0.157,0.189,-0.015],[0.022,0.159,0.19,-0.015]],STRIP,0.014)
	part(model,head+Vector3(0,-0.099,-0.167),Vector3(0.113,0.082,0.061),UNIFORM)
	for j in 3:
		part(model,head+Vector3(0,-0.122+j*0.023,-0.2),Vector3(0.077,0.011,0.012),DARK)
	# Raised brow, replaceable filter and ribbed neck seal.
	plate(model,head,[[0.042,0.165,0.216,-0.007],[0.064,0.17,0.215,-0.004],[0.081,0.159,0.198,0]],DARK,-0.008)
	plate(model,head,[[-0.151,0.102,0.11,-0.072],[-0.104,0.117,0.124,-0.061],[-0.071,0.137,0.128,-0.039]],UNIFORM,0.009)
	for i in 3:
		part(model,head+Vector3(0,-0.124+i*0.023,-0.205),Vector3(0.081,0.011,0.017),DARK)
	part(model,head+Vector3(0,0.141,-0.157),Vector3(0.081,0.038,0.054),DARK).rotation.x = 0.54
	part(model,head+Vector3(0,0.145,-0.189),Vector3(0.04,0.011,0.01),ENAMEL)
	part(model,Vector3(0,0.929,0),Vector3(0.44,0.088,0.31),DARK)
	part(model,Vector3(0,0.931,-0.164),Vector3(0.116,0.076,0.044),ALLOY)
	part(model,Vector3(0,0.93,-0.19),Vector3(0.067,0.04,0.021),VISOR)
	held_gun = Node3D.new()
	model.add_child(held_gun)
	part(held_gun,Vector3(0.096,1.29,-0.557),Vector3(0.091,0.108,0.365),DARK)
	part(held_gun,Vector3(0.096,1.33,-0.584),Vector3(0.104,0.055,0.238),ALLOY)
	spur(held_gun,Vector3(0.096,1.289,-0.72),Vector3(0.096,1.289,-0.805),0.048,0.038,DARK)
	for k in 5:
		part(held_gun,Vector3(0.096,1.36,-0.51-k*0.039),Vector3(0.077,0.022,0.021),DARK)
	part(held_gun,Vector3(0.096,1.28,-0.726),Vector3(0.108,0.116,0.106),UNIFORM)
	batch_parts(held_gun)
	for s in [-1.0,1.0]:
		part(model,Vector3(0.15*s,1.241,0.221),Vector3(0.057,0.407,0.105),ALLOY)
		part(model,Vector3(0.15*s,1.113,0.221),Vector3(0.061,0.054,0.108),ENAMEL)
		# Mounts sit outside the visor gasket.
		spur(model,head+Vector3(s*0.176,0,0),head+Vector3(s*0.191,0,0),0.066,0.059,DARK)
		spur(model,head+Vector3(s*0.191,0,0),head+Vector3(s*0.194,0,0),0.043,0.04,ALLOY)
		part(model,head+Vector3(s*0.196,0,0),Vector3(0.008,0.014,0.055),STRIP)
		part(model,head+Vector3(s*0.113,0.084,-0.151),Vector3(0.035,0.04,0.043),ENAMEL)
		spur(model,head+Vector3(s*0.084,-0.125,-0.15),head+Vector3(s*0.108,-0.096,-0.184),0.042,0.034,DARK)
		for j in 4:
			part(model,Vector3(s*0.1,1.07+j*0.044,-0.164-j*0.007),Vector3(0.097,0.025,0.043),DARK).rotation.y = -0.29*s
		part(model,Vector3(s*0.173,1.286,-0.165),Vector3(0.073,0.082,0.049),DARK).rotation.z = -0.25*s
		part(model,Vector3(s*0.173,1.286,-0.195),Vector3(0.054,0.032,0.012),ALLOY).rotation.z = -0.25*s
		part(model,Vector3(s*0.24,0.913,0),Vector3(0.076,0.14,0.154),UNIFORM)
		spur(model,head+Vector3(0.143*s,0,0),head+Vector3(0.181*s,0,0),0.086,0.073,UNIFORM)
		spur(model,head+Vector3(0.062*s,-0.118,-0.155),head+Vector3(0.132*s,-0.064,-0.094),0.039,0.041,ALLOY)
		part(model,Vector3(0.16*s,1.355,-0.151),Vector3(0.071,0.185,0.038),UNIFORM).rotation.z = -0.25*s
		part(model,Vector3(0.137*s,0.887,-0.133),Vector3(0.114,0.149,0.107),UNIFORM)
		part(model,Vector3(0.137*s,0.924,-0.191),Vector3(0.111,0.043,0.023),DARK)
		var arm := Node3D.new()
		model.add_child(arm)
		arms.append(arm)
		arm.position = Vector3(0.25*s,1.346,0)
		var elbow := Vector3(s*0.067,-0.223,-0.189)
		var fist := Vector3(0.096-0.25*s,-0.061,-0.415 if s>0 else -0.53)
		spur(arm,Vector3.ZERO,elbow,0.106,0.077,DARK)
		plate(arm,Vector3(0.031*s,0,-0.02),[[-0.105,0.118,0.144,0],[-0.018,0.114,0.134,0],[0.093,0.094,0.127,0],[0.125,0,0,0]],ENAMEL if s<0 else ALLOY,0.029)
		spur(arm,elbow,fist,0.087,0.056,UNIFORM)
		spur(arm,elbow.lerp(fist,0.64),elbow.lerp(fist,0.83),0.074,0.066,ALLOY)
		part(arm,fist,Vector3(0.15,0.143,0.16),DARK,true)
		if s>0:
			# Keep both hilt sockets attached to the animated right fist.
			blade_mesh = part(arm,fist+Vector3.FORWARD*0.22,Vector3(0.045,0.047,0.39),STRIP,true)
			blade_mesh.hide()
			sword_hilt = Node3D.new()
			arm.add_child(sword_hilt)
			sword_hilt.position = fist
			sword_hilt.hide()
			const VIOLET := Color("ad51ff")
			const CORE := Color("fceaff")
			spur(sword_hilt,Vector3.DOWN*0.15,Vector3.UP*0.14,0.024,0.03,DARK)
			part(sword_hilt,Vector3.UP*0.1,Vector3(0.185,0.041,0.067),ALLOY)
			part(sword_hilt,Vector3.UP*0.136,Vector3(0.118,0.022,0.064),VIOLET)
			part(sword_hilt,Vector3.UP*0.18,Vector3(0.068,0.07,0.053),CORE)
			var start := Vector3(0,0.14,0)
			var mid := Vector3(0,0.71,0)
			var tip := Vector3(0.045,0.94,0)
			spur(sword_hilt,start,mid,0.048,0.035,VIOLET)
			spur(sword_hilt,mid,tip,0.035,0.001,VIOLET)
			spur(sword_hilt,start+Vector3.LEFT*0.034,mid+Vector3.LEFT*0.023,0.023,0.017,CORE)
			spur(sword_hilt,mid+Vector3.LEFT*0.023,tip,0.017,0.001,CORE)
			batch_parts(sword_hilt)
		# Wrist seal, segmented gloves and shoulder identification panel.
		part(arm,elbow,Vector3(0.173,0.177,0.165),DARK,true)
		spur(arm,elbow.lerp(fist,0.23),elbow.lerp(fist,0.56),0.094,0.08,DARK)
		spur(arm,elbow.lerp(fist,0.57),elbow.lerp(fist,0.61),0.081,0.079,ENAMEL)
		for j in 3:
			part(arm,fist+Vector3(s*0.043,-0.045+j*0.029,-0.024),Vector3(0.064,0.026,0.099),UNIFORM,true)
		part(arm,Vector3(s*0.135,-0.017,-0.028),Vector3(0.024,0.109,0.118),DARK)
		for j in 2:
			part(arm,Vector3(s*0.15,-0.036+j*0.038,-0.027),Vector3(0.01,0.014,0.079),ALLOY).rotation.x = -0.31
		var leg := Node3D.new()
		model.add_child(leg)
		leg.position = Vector3(0.126*s,0.83,0)
		legs.append(leg)

		# Separate knee and ankle allow the lower leg to fold on crouch and recovery.
		var shin := Node3D.new()
		var boot := Node3D.new()
		leg.add_child(shin)
		shin.add_child(boot)
		shins.append(shin)
		boots.append(boot)
		shin.position.y = -0.38
		boot.position.y = -0.38
		plate(leg,Vector3.ZERO,[[-0.39,0.081,0.095,0],[-0.26,0.101,0.112,0],[-0.135,0.12,0.14,0],[0.044,0.112,0.117,0]],UNIFORM)
		plate(leg,Vector3.ZERO,[[-0.25,0.108,0.123,0],[-0.197,0.117,0.138,0]],DARK)
		part(leg,Vector3(0.105*s,-0.183,-0.022),Vector3(0.091,0.19,0.138),DARK)
		part(leg,Vector3(0.148*s,-0.123,-0.022),Vector3(0.024,0.046,0.144),ALLOY)
		spur(shin,Vector3.ZERO,Vector3.DOWN*0.378,0.102,0.074,DARK)
		plate(shin,Vector3.ZERO,[[-0.292,0.08,0.078,0],[-0.117,0.099,0.112,0.012],[-0.079,0.105,0.104,0.009]],UNIFORM,0.018)
		part(shin,Vector3(0,-0.174,-0.084),Vector3(0.067,0.14,0.025),DARK).rotation.x = -0.19
		part(shin,Vector3(0,-0.027,-0.076),Vector3(0.202,0.224,0.134),DARK,true)
		plate(shin,Vector3(0,0,-0.076),[[-0.091,0.059,0.047,0],[-0.038,0.091,0.086,0],[0.045,0.093,0.067,0],[0.062,0.065,0.042,0]],ALLOY,0.023)
		plate(boot,Vector3.ZERO,[[-0.09,0.09,0.157,-0.033],[-0.048,0.095,0.165,-0.036],[-0.023,0.094,0.16,-0.038],[0.028,0.089,0.102,0],[0.105,0.084,0.084,0]],DARK)
		plate(boot,Vector3.ZERO,[[-0.068,0.094,0.165,-0.036],[-0.044,0.098,0.172,-0.036]],UNIFORM)
		batch_parts(shin)
		batch_parts(boot)

var shins: Array[Node3D] = []
var boots: Array[Node3D] = []
var last_origin := Vector3.INF
var stride_blend := 0.0
var stride_direction := Vector2.UP

func animate(dt: float, _speed: float):
	# Measured floor travel works for both network interpolation and local motion.
	var travel := basis.inverse()*(position-last_origin) if last_origin.is_finite() else Vector3.ZERO
	last_origin = position
	var flat := Vector2(travel.x,travel.z)
	var distance := flat.length()
	if distance>0.85 or hp<=0 or slide_left>0:
		distance = 0
	if distance>0.0001:
		stride_direction = stride_direction.lerp(flat.normalized(),minf(dt*16,1))
	stride_blend = move_toward(stride_blend,clampf(distance/maxf(dt,0.001)/3.7,0,1),dt*8)
	step = fmod(step+distance*3.65,TAU)
	var sway := sin(step)*stride_blend
	var bounce := absf(cos(step))*stride_blend
	var pulse := sin(Time.get_ticks_msec()*0.004 + get_instance_id()%13)
	if enemy:
		skull.rotation.z = pulse*0.067
		skull.rotation.y = 0.055*sway+0.02*pulse
		model.rotation.z = sway*0.055
		for i in 2:
			var side := 1 if i else -1
			mandibles[i].rotation.z = side*(0.12+0.09*pulse)
			legs[i].rotation.x = sway*0.55*side
			arms[i].rotation.x = -0.22-0.39*sway*side
			arms[i].rotation.y = 0.14*sway*side
		model.rotation.x = -0.115
		model.position.y = 0.034*bounce
		return
	sword_hilt.visible = sword_time>0 and hp>0
	blade_mesh.visible = blade_time>0 and hp>0 and not sword_hilt.visible
	held_gun.visible = not sword_hilt.visible and not blade_mesh.visible
	arms[0].rotation = Vector3.ZERO
	arms[1].rotation = Vector3.ZERO
	if sword_hilt.visible:
		# Match the first-person stroke with the blade travelling across
		# the forward arc at contact, dropping low on recovery.
		var progress := 1.0-blade_time/SWING
		var windup := smoothstep(0,0.155,progress)
		var cut := smoothstep(0.155,0.495,progress)
		var recover := smoothstep(0.51,1,progress)
		var bank := sin(PI*recover)
		arms[0].rotation = Vector3(-0.62,0.57,0.0)
		arms[1].rotation = Vector3(0.34*windup-0.5*cut+0.16*recover-0.44*bank,
			-0.44-0.71*windup+1.78*cut-1.07*recover,0.0)
		var angle := -0.16+0.78*windup-2.04*cut+1.26*recover
		var elevation := 0.88-0.07*windup-0.99*cut+1.06*recover-0.64*bank
		var right := Vector3(cos(angle),0,sin(angle))
		var edge := Vector3(sin(angle)*cos(elevation),sin(elevation),-cos(angle)*cos(elevation))
		sword_hilt.basis = arms[1].basis.inverse()*Basis(right,edge,right.cross(edge))
	elif blade_mesh.visible:
		arms[1].rotation.y = 0.67*sin(PI*blade_time/SWING)
	model.rotation.x = -1.3 if hp<=0 else 0.0
	model.position.y = 0.14 if hp<=0 else eye-1.57+0.005*pulse-0.039*stride_blend+0.018*bounce
	var lowered := clampf((1.57-eye)/0.55,0,1)
	for i in 2:
		var sign_side := 1 if i else -1
		var swing := sway*sign_side
		var lift := maxf(0,cos(step)*sign_side)*stride_blend
		var forward := -swing*stride_direction.y*0.33 + sign_side*0.06+lowered*0.14
		var down := 0.74+model.position.y-0.125*lift
		if slide_left>0:
			forward = lerpf(forward,0.66+sign_side*0.06,lowered)
		var reach := clampf(Vector2(forward,down).length(),0.12,0.757)
		var bend := acos(reach/0.76)
		legs[i].rotation.x = atan2(forward,down)+bend
		legs[i].rotation.z = sign_side*0.038+swing*stride_direction.x*0.49
		shins[i].rotation.x = -2*bend
		boots[i].rotation.x = -legs[i].rotation.x+2*bend-lift*0.33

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
	return [position,rotation.y,hp,points,kills,slot,guns,magazines,tiers,offer,quality,shots,hit,reload_time,hurt,patches,patch_time,blade_time,stamina,eye,slide_left,slide_dir,recovery,exhausted,crouched,sprinting,reserves,refills,infinite_time,sword_time,max_ammo_notice,shield,shield_delay]

func unpack(s: Array):
	target = s[0]
	hp = s[2]
	points = s[3]
	kills = s[4]
	slot = s[5]
	guns = s[6]
	magazines = s[7]
	# Keep legacy snapshot positions 8 and 10, deriving rarity from gun IDs.
	offer = s[9]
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
	refills = s[27]
	infinite_time = s[28]
	sword_time = s[29]
	max_ammo_notice = s[30]
	shield = s[31]
	shield_delay = s[32]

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

# Store the neutral bind pose once. The surfaces are shared across the horde,
# but material overrides stay per actor so specialists can change their tint.
static var hunter_pose := []

func save_pose():
	var joints := [model,skull]+mandibles+arms+legs
	for joint in joints:
		var meshes := []
		for piece in joint.get_children():
			if piece is MeshInstance3D:
				meshes.append([piece.mesh,materials.find_key(piece.material_override)])
		hunter_pose.append([joints.find(joint.get_parent()),joint.transform,meshes])

func restore_pose():
	var joints := [model]
	for i in hunter_pose.size():
		var bind: Array = hunter_pose[i]
		if i:
			var joint := Node3D.new()
			joints[bind[0]].add_child(joint)
			joint.transform = bind[1]
			joints.append(joint)
		for surface in bind[2]:
			var piece := MeshInstance3D.new()
			piece.mesh = surface[0]
			piece.material_override = materials[surface[1]]
			joints[i].add_child(piece)
	skull = joints[1]
	mandibles.assign(joints.slice(2,4))
	arms.assign(joints.slice(4,6))
	legs.assign(joints.slice(6,8))

# A series of tapered elliptical rings follows each limb, horn or tooth.
# Transport the across-axis between tangents so the profile tracks the bend.
func sheath(parent: Node3D, line: Array, radii: Array, tint: Color, flat:=1.0):
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var across := Vector3.RIGHT
	var last := PackedVector3Array()
	for i in line.size():
		var axis: Vector3 = (line[mini(i+1,line.size()-1)]-line[maxi(0,i-1)]).normalized()
		if absf(axis.dot(across))>0.94:
			across = Vector3.UP if absf(axis.y)<0.9 else Vector3.BACK
		var normal := axis.cross(across).normalized()
		across = normal.cross(axis)
		var ring := PackedVector3Array()
		for j in 8:
			var a := TAU*j/8.0
			ring.append(line[i]+(across*cos(a)+normal*sin(a)*flat)*radii[i])
		if i>0:
			for j in 8:
				var n := (j+1)%8
				for v in [last[j],ring[j],ring[n],last[j],ring[n],last[n]]:
					st.set_uv(Vector2(v.x+0.37*v.z,v.y)*2.0)
					st.add_vertex(v)
		last = ring
	st.generate_normals()
	st.index()
	var m := MeshInstance3D.new()
	m.mesh = st.commit()
	m.material_override = materials[tint]
	parent.add_child(m)

func make_hunter():
	var hide := StandardMaterial3D.new()
	hide.roughness = 0.33
	hide.metallic = 0.19
	hide.albedo_color = CARAPACE
	if ResourceLoader.exists("res://art/chitin.webp"):
		hide.albedo_texture = load("res://art/chitin.webp")
		hide.albedo_color = Color("f9ede6")
		hide.uv1_triplanar = true
		hide.uv1_scale = Vector3.ONE*1.25
		hide.emission_enabled = true
		hide.emission = Color("212932")
	materials[CARAPACE] = hide
	var tendon := hide.duplicate() as StandardMaterial3D
	tendon.albedo_color = Color("8e514a")
	tendon.emission = Color("251317")
	tendon.roughness = 0.63
	tendon.metallic = 0.05
	materials[JOINT] = tendon
	var fang := StandardMaterial3D.new()
	fang.albedo_color = IVORY
	fang.roughness = 0.45
	materials[IVORY] = fang
	for tint in [CORONA,Color("240b0f")]:
		var mat := StandardMaterial3D.new()
		mat.albedo_color = tint
		mat.roughness = 0.58
		mat.emission_enabled = tint==CORONA
		mat.emission = tint
		materials[tint] = mat
	if not hunter_pose.is_empty():
		restore_pose()
		return
	# Narrow belly, flared ribcage and overlapping dorsal armour.
	plate(model,Vector3.ZERO,[[0.71,0.035,0.04,0.04],[0.81,0.212,0.146,0.03],[0.98,0.157,0.148,0.055],[1.17,0.209,0.187,0.021],[1.341,0.337,0.245,0.02],[1.474,0.268,0.205,0.018],[1.53,0.155,0.193,-0.046],[1.563,0.01,0.01,-0.078]],JOINT)
	for k in 6:
		var base := Vector3(0,1.08+0.078*k,0.155)
		sheath(model,[base,base+Vector3(0,0.071,0.074),base+Vector3(0,0.113,0.147),base+Vector3(0,0.13,0.211)],[0.07,0.096,0.06,0.001],CARAPACE,0.72)
	part(model,Vector3(0,1.21,-0.186),Vector3(0.072,0.158,0.078),CORONA,true)
	for k in 3:
		plate(model,Vector3(0,0.87+0.086*k,-0.023),[[-0.093,0.064,0.079,0.01],[-0.023,0.155,0.129,0.018],[0.047,0.187,0.148,0],[0.062,0.15,0.125,0]],CARAPACE,0.039)
	skull = Node3D.new()
	model.add_child(skull)
	skull.position = Vector3(0,1.569,-0.18)
	# Dark buccal cavity beneath the projecting beak and sweeping cranial hood.
	part(skull,Vector3(0,-0.042,-0.131),Vector3(0.215,0.197,0.141),Color("240b0f"),true)
	plate(skull,Vector3.ZERO,[[-0.075,0.116,0.124,-0.038],[0.018,0.163,0.196,-0.01],[0.102,0.187,0.246,0.024],[0.161,0.186,0.291,0.086],[0.221,0.153,0.242,0.16],[0.261,0.11,0.152,0.249],[0.291,0.005,0.016,0.351]],CARAPACE,0.024)
	sheath(skull,[Vector3(0,0.033,-0.231),Vector3(0,0.133,-0.191),Vector3(0,0.22,-0.053),Vector3(0,0.286,0.172),Vector3(0,0.325,0.405)],[0.002,0.05,0.068,0.052,0.001],CARAPACE,0.81)
	for s in [-1.0,1.0]:
		for k in 5:
			var b := Vector3(0.038*s,1.055+k*0.073,-0.151-minf(k*0.023,0.071))
			var width := 0.159+0.032*k
			var lip := b+Vector3(0.032*s,0.02,-0.008)
			var arch := b+Vector3(width*0.63*s,0.087,0.025)
			var flank := b+Vector3(width*s,0.134,0.196)
			sheath(model,[b,lip,arch,flank,flank+Vector3(-0.096*s,0.005,0.176)],[0.003,0.042,0.067,0.083,0.011],CARAPACE,0.78)
			if k in [1,2,3]:
				sheath(model,[lip+Vector3(0,-0.024,-0.024),arch+Vector3(0,-0.027,-0.047),flank+Vector3(0,-0.031,-0.051)],[0.006,0.012,0.001],CORONA)
		# Shoulder blades grow out and back like a mantis carapace.
		for k in 3:
			var base := Vector3(s*(0.216+0.062*k),1.436-k*0.037,0.026)
			var arc := base+Vector3(s*(0.078+0.04*k),0.156-k*0.021,0.094)
			var apex := arc+Vector3(s*(0.043+0.03*k),0.16-k*0.032,0.15)
			sheath(model,[base-Vector3.UP*0.078,base,arc,apex,apex+Vector3(s*(-0.034+0.025*k),0.092-k*0.03,0.131)],[0.03,0.131,0.108,0.049,0.002],CARAPACE,1.19)
			sheath(model,[base+Vector3(0,0,-0.155),arc+Vector3(0,0,-0.141),apex+Vector3(0,0,-0.059)],[0.002,0.016,0.002],CORONA)
		# Recessed ocular pits and sweeping supraorbital crest.
		sheath(skull,[Vector3(0.008*s,0.021,-0.217),Vector3(0.106*s,0.07,-0.183),Vector3(0.168*s,0.115,-0.081),Vector3(0.205*s,0.199,0.083),Vector3(0.179*s,0.304,0.304)],[0.026,0.073,0.085,0.061,0.001],CARAPACE,0.71)
		part(skull,Vector3(0.086*s,0.025,-0.206),Vector3(0.114,0.043,0.049),CORONA,true).rotation.z = s*0.36
		for k in 3:
			part(skull,Vector3((0.143+0.019*k)*s,0.051+0.017*k,-0.169+0.034*k),Vector3.ONE*(0.033-0.005*k),CORONA,true)
		for k in 5:
			var base := Vector3((0.009+0.017*k)*s,-0.007,-0.213+k*0.004)
			var length := 0.044+0.025*(k%2)
			sheath(skull,[base,base+Vector3(0,-length*0.48,-0.016),base+Vector3(-0.008*s,-length,0)],[0.011,0.009,0.001],IVORY)
		var jaw := Node3D.new()
		skull.add_child(jaw)
		mandibles.append(jaw)
		jaw.position = Vector3(0.126*s,-0.006,-0.117)
		var hinge := Vector3(0.05*s,-0.067,-0.059)
		var fang_base := Vector3(0.01*s,-0.148,-0.137)
		sheath(jaw,[Vector3.ZERO,hinge,fang_base],[0.051,0.053,0.03],CARAPACE)
		sheath(jaw,[fang_base,fang_base+Vector3(-0.052*s,-0.012,-0.039),fang_base+Vector3(-0.102*s,0.046,-0.063)],[0.031,0.022,0.001],IVORY)
		for k in 3:
			var tooth := hinge.lerp(fang_base,(k+1)*0.24)
			spur(jaw,tooth,tooth+Vector3(-0.081*s,0.024,-0.045),0.014,0.001,IVORY)
		var arm := Node3D.new()
		model.add_child(arm)
		arms.append(arm)
		arm.position = Vector3(0.304*s,1.352,0)
		var elbow := Vector3(0.166*s,-0.26,-0.104)
		var palm := Vector3(0.057*s,-0.084,-0.538)
		sheath(arm,[Vector3.UP*0.051,Vector3.ZERO,elbow*0.46,elbow],[0.071,0.151,0.119,0.076],CARAPACE)
		part(arm,elbow,Vector3.ONE*0.191,JOINT,true)
		sheath(arm,[elbow,elbow.lerp(palm,0.26),elbow.lerp(palm,0.69),palm],[0.079,0.119,0.083,0.058],CARAPACE,1.12)
		sheath(arm,[elbow.lerp(palm,0.52),elbow+Vector3(0.074*s,0.03,0),elbow+Vector3(0.156*s,0.084,0.146)],[0.095,0.067,0.001],CARAPACE)
		part(arm,palm,Vector3(0.167,0.139,0.201),JOINT,true)
		for j in [-1.0,0.0,1.0]:
			var hook := palm+Vector3(j*0.076,0.041-absf(j)*0.021,-0.139+absf(j)*0.039)
			sheath(arm,[palm+Vector3(j*0.037,0,0),hook,hook+Vector3(j*0.02,-0.042,-0.069)],[0.047,0.036,0.025],CARAPACE)
			sheath(arm,[hook+Vector3(j*0.02,-0.042,-0.069),hook+Vector3(j*0.013,-0.114,-0.093),hook+Vector3(-j*0.015,-0.188,-0.067)],[0.025,0.017,0.001],IVORY)
		var leg := Node3D.new()
		legs.append(leg)
		model.add_child(leg)
		leg.position = Vector3(0.137*s,0.848,0.044)
		var knee := Vector3(0.083*s,-0.317,-0.203)
		var hock := Vector3(0.033*s,-0.584,0.137)
		var heel := Vector3(0.064*s,-0.765,-0.04)
		sheath(leg,[Vector3.ZERO,knee*0.41,knee*0.73,knee],[0.108,0.144,0.124,0.091],JOINT)
		sheath(leg,[Vector3(0.047*s,0.013,-0.066),knee*0.47+Vector3(0.044*s,0,-0.064),knee+Vector3(0,0,-0.054),knee+Vector3(0,-0.101,-0.099)],[0.05,0.119,0.091,0.001],CARAPACE)
		sheath(leg,[knee,knee.lerp(hock,0.31),hock,hock+Vector3(0,0.036,0.146)],[0.104,0.117,0.062,0.001],CARAPACE)
		sheath(leg,[hock,hock.lerp(heel,0.61),heel],[0.069,0.046,0.072],JOINT)
		for j in [-1.0,0.0,1.0]:
			var toe := heel+Vector3(j*0.085,-0.025,-0.158+absf(j)*0.041)
			sheath(leg,[heel,toe,toe+Vector3(0.011*j,-0.022,-0.062)],[0.056,0.039,0.002],CARAPACE)
	batch_parts(model)
	for limb in arms+legs+mandibles+[skull]:
		batch_parts(limb)
	save_pose()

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
