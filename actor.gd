extends CharacterBody3D

const SKIN := Color("928976")
const DARK := Color("20252a")
const UNIFORM := Color("485f68")
const CROUCH := 512
enum Species { HUNTER, SIPHON, WARDEN, NEEDLEBACK, ORACLE }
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
const THROW := 1024
const SNIPER := 8
const CANNON := 9
const BOW := 10
const SWORD := 11
const CYBER := 12 # Equipment offer only. Never index GUNS with this.
const GRENADE_CAP := 2
const CYBER_CHANCE := 0.12
var grenades := -1 # -1 is locked, zero is owned and empty.
var throw_delay := 0.0
const SWING := 0.6
const IMPACT := SWING*0.68
var blade_time := 0.0
var blade_mesh: Node3D
var held_gun: MeshInstance3D
var held_model := -1
var sword_hilt: Node3D
var infinite_time := 0.0
var max_ammo_notice := 0.0
var sword_time := 0.0
var sword_active: bool:
	get: return sword_time>0 or weapon==SWORD
var arena_blade: Node3D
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
# Survival keeps its original vending pool. The sword uses the melee path.
const WEAPONS = GUNS + [
	["Longwatch",150,3,1.35,2.25,1,15],
	["Starfall",135,1,1.0,3.2,1,6],
	["Arcstring",105,1,0.65,0.95,1,12],
	["Sundering",50,1,SWING,1.0,0,0]
]
# Indexed by gun ID. The starter never enters the vending pool.
enum Rarity { COMMON, UNCOMMON, RARE, EPIC, LEGENDARY }
const RARITY = [Rarity.COMMON, Rarity.COMMON, Rarity.UNCOMMON, Rarity.UNCOMMON,
	Rarity.RARE, Rarity.EPIC, Rarity.EPIC, Rarity.LEGENDARY,
	Rarity.LEGENDARY, Rarity.LEGENDARY, Rarity.LEGENDARY, Rarity.LEGENDARY]
const OFFER_WEIGHT = [30,18,13,9,3]
const TIERS = ["Common","Uncommon","Rare","Epic","Legendary"]
const TINTS = [Color("cbc5bb"),Color("61df8f"),Color("54c9ff"),Color("cb8fff"),Color("ffaf35")]
const SHIELD_CAPACITY := 50
const SHIELD_DELAY := 4.0
const SHIELD_RATE := 10.0
var shield := -1 # A depleted emitter stays equipped at zero.
var shield_delay := 0.0
var shield_fraction := 0.0
const HEAL_DELAY := 2.8
const HEAL_RATE := 28.0
var heal_fraction := 0.0
var hp := 100
var dead := false
var bleed_left := 0.0
var revive_progress := 0.0
var rescuer_id := 0
var rescue_sign: Label3D
var points := 0
var earned := 0
var scored := []
var patches := 0
var patching := -1
var patch_time := 0.0
var kills := 0
# Match totals belong to the host. Send them once when the run ends.
var revives := 0
var downs := 0
var deaths := 0
var callsign := ""
const EMPTY := -1
var slot := 0
var guns := [0,EMPTY]
# Installed mods belong to a specific copy, even when both slots hold the same model.
enum Mod { DAMAGE, RATE, RELOAD, MAGAZINE, RESERVE }
const MOD_LIMIT := 3
const MOD_TAGS := ["DMG", "RPM", "RLD", "MAG", "RES"]
const MOD_DETAILS := ["+30% damage", "+20% fire rate", "−25% reload time", "+40% magazine capacity", "+50% reserve capacity"]
var mods := [[],[]]
const EVOLUTION_COST := 7500
const EVOLUTION_NAMES := ["Supernova","Arc Runner","Hellfire","Overdrive","Railbreaker","Solar Collapse","Thunder Siege","Event Horizon"]
var evolved := [false,false]
var evo_charge := [0,0]
var spin := 0
var stunned := 0.0

func evolution_name(index: int = slot) -> String:
	return EVOLUTION_NAMES[guns[index]] if guns[index]>=0 and guns[index]<GUNS.size() else ""

func is_evolved(index: int = slot) -> bool:
	return evolved[index] and not evolution_name(index).is_empty()

# Count trigger pulls on the host, independently of pellet count, swaps and reloads.
func charged_shot() -> bool:
	if not is_evolved() or weapon not in [6,7]:
		return false
	evo_charge[slot] = (evo_charge[slot]+1) % (15 if weapon==6 else 25)
	return evo_charge[slot]==0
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
	get: return Rarity.RARE if offer==CYBER else RARITY[offer]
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
var prey_id := 0
var step := 0.0
var model := Node3D.new()
var legs: Array[Node3D] = []
var enemy := false
# Layer 4 is the pressure barrier. The suit stays equipped for this entire run.
var suited := false:
	set(value):
		suited = value
		set_collision_mask_value(4,not enemy and not suited)
var arms := []
var materials := {}

func take_hit(damage: int):
	var absorbed := clampi(shield,0,damage)
	if shield>=0:
		shield -= absorbed
		shield_delay = SHIELD_DELAY
		shield_fraction = 0.0
	hp = maxi(0,hp-(damage-absorbed))
	hurt = HEAL_DELAY
	heal_fraction = 0

func recover_health(dt: float):
	if hp<=0:
		return
	var active_time := maxf(0,dt-hurt)
	hurt = maxf(0,hurt-dt)
	if hp>=100:
		heal_fraction = 0
		return
	heal_fraction += active_time*HEAL_RATE
	var restored := floori(heal_fraction+0.000001)
	heal_fraction -= restored
	hp = mini(100,hp+restored)

func down(seconds: float):
	if dead or bleed_left>0:
		return
	downs += 1
	hp = 0
	bleed_left = seconds
	shield = -1
	shield_delay = 0
	shield_fraction = 0
	blade_time = 0
	sword_time = 0
	reload_time = 0
	patch_time = 0
	slide_left = 0
	buttons = 0
	revive_progress = 0
	rescuer_id = 0

func bleed_out():
	if dead:
		return
	deaths += 1
	dead = true
	bleed_left = 0
	revive_progress = 0
	rescuer_id = 0
	slot = 0
	guns = [0,EMPTY]
	mods = [[],[]]
	evolved = [false,false]
	evo_charge = [0,0]
	spin = 0
	magazines = [GUNS[0][2],0]
	reserves = [GUNS[0][6],0]
	infinite_time = 0
	cooldown = 0
	collision_layer = 0

func stand_up(health: int):
	dead = false
	bleed_left = 0
	revive_progress = 0
	rescuer_id = 0
	collision_layer = 2
	hp = health
	hurt = 0.8 if health<100 else 0.0
	heal_fraction = 0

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
	if grenades<0 and randf()<CYBER_CHANCE:
		offer = CYBER
		return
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
		var capacity := max_reserve(owned)
		var price := refill_price()
		if points>=price and reserves[owned]<capacity:
			points -= price
			refills += 1
			reserves[owned] = capacity
		return
	var cost: int = [650,800,950][which]
	if points < cost:
		return
	if which==2 and offer==CYBER:
		if grenades<0:
			points -= cost
			grenades = GRENADE_CAP
			roll()
		return
	points -= cost
	if guns[1]==EMPTY:
		slot = 1
	guns[slot] = offer if which == 2 else which+1
	mods[slot] = []
	evolved[slot] = false
	evo_charge[slot] = 0
	spin = 0
	magazines[slot] = max_magazine()
	reserves[slot] = max_reserve()
	reload_time = 0
	cooldown = 0.25
	if which == 2:
		roll(weapon)

func refill_loadout():
	if grenades>=0:
		grenades = GRENADE_CAP
	for i in guns.size():
		if guns[i]!=EMPTY:
			magazines[i] = max_magazine(i)
			reserves[i] = max_reserve(i)
	reload_time = 0.0
	max_ammo_notice = 3.0

func max_reserve(index: int = slot) -> int:
	if guns[index]==EMPTY:
		return 0
	var base: int = WEAPONS[guns[index]][6]
	return roundi(base*1.5) if Mod.RESERVE in mods[index] else base

func max_magazine(index: int = slot) -> int:
	if guns[index]==EMPTY:
		return 0
	var base: int = WEAPONS[guns[index]][2]
	return roundi(base*1.4) if Mod.MAGAZINE in mods[index] else base

func reload_duration() -> float:
	return WEAPONS[weapon][4]*(0.75 if Mod.RELOAD in mods[slot] else 1.0)

func fire_interval() -> float:
	var boost := 1.0+spin*0.035 if weapon==3 and is_evolved() else 1.0
	return WEAPONS[weapon][3]/boost/(1.2 if Mod.RATE in mods[slot] else 1.0)

func mod_price() -> int:
	if mods[slot].size()==MOD_LIMIT:
		return EVOLUTION_COST
	return 2500+1000*mods[slot].size()

func modify_weapon() -> bool:
	if hp<=0 or sword_time>0 or evolution_name().is_empty() or is_evolved() or points<mod_price():
		return false
	if mods[slot].size()==MOD_LIMIT:
		points -= EVOLUTION_COST
		evolved[slot] = true
		return true
	var available := Mod.values()
	for installed in mods[slot]:
		available.erase(installed)
	var old_mag := max_magazine()
	var old_reserve := max_reserve()
	var old_reload := reload_duration()
	points -= mod_price()
	mods[slot].append(available.pick_random())
	# Give only the new space, without refilling spent ammunition.
	magazines[slot] += max_magazine()-old_mag
	reserves[slot] += max_reserve()-old_reserve
	reload_time *= reload_duration()/old_reload
	return true

func swap_guns():
	if guns[1-slot]==EMPTY:
		return
	spin = 0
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
	collision_mask = 1 if enemy or suited else 9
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
		specialize(Species.HUNTER)
		return
	make_operator()
	batch_parts(model)
	for limb in arms+legs:
		batch_parts(limb)
	# Attach after batching so the articulated Blender assemblies retain their shaders.
	dress_operator()

const RANGER := preload("res://art/armory/ranger.glb")
static var armor_kit := preload("res://station_kit.gd").new()
var helmet: MeshInstance3D
var air_pack: MeshInstance3D
var gun_rest: Transform3D
var aim_angle := 0.0

func dress_operator():
	var beacon := Color("178aa2")
	armor_kit.mount(model,RANGER,Vector3.UP,beacon)
	helmet = armor_kit.mount(model,RANGER,Vector3(0,1.639,-0.033),beacon,"Slide")
	air_pack = armor_kit.mount(model,RANGER,Vector3.UP,Color("248960"),"Pump")
	air_pack.visible = suited
	for arm in arms:
		armor_kit.mount(arm,RANGER,Vector3.ZERO,beacon,"Magazine")
	gun_rest = held_gun.transform

func pose_operator(dt: float, sway: float):
	air_pack.visible = suited
	var prone := crawling()
	var look := clampf(pitch,-0.65,0.65)
	var tilt := 0.95+look*0.42 if prone else look*0.65
	helmet.rotation.x = lerpf(helmet.rotation.x,tilt,minf(1.0,dt*14))
	helmet.rotation.z = 0.032*sway
	# Both fists and the weapon rotate around the same shoulder line.
	var ready := held_gun.visible and not prone
	var target_angle := clampf(look,-0.52,0.52)-0.28 if sprinting else look
	aim_angle = lerpf(aim_angle,target_angle if ready else 0.0,minf(1.0,dt*14))
	if ready:
		var pivot: Vector3 = Vector3.UP*arms[0].position.y
		var turn := Basis(Vector3.RIGHT,aim_angle)
		held_gun.transform = Transform3D(turn,pivot-turn*pivot)*gun_rest
		for arm in arms:
			arm.rotation.x = aim_angle

# Bake same-material rigid pieces together while leaving the joints articulated.
func batch_parts(root: Node3D):
	var groups := {}
	for node in root.get_children():
		if not node is MeshInstance3D or node==blade_mesh or node==held_gun:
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
	part(model,Vector3(0,0.929,0),Vector3(0.44,0.088,0.31),DARK)
	part(model,Vector3(0,0.931,-0.164),Vector3(0.116,0.076,0.044),ALLOY)
	part(model,Vector3(0,0.93,-0.19),Vector3(0.067,0.04,0.021),VISOR)
	held_gun = MeshInstance3D.new()
	model.add_child(held_gun)
	held_gun.position = Vector3(0.096,1.29,-0.41)
	held_gun.rotation.y = PI/2
	held_gun.scale = Vector3.ONE*0.78
	for s in [-1.0,1.0]:
		part(model,Vector3(0.137*s,0.887,-0.133),Vector3(0.114,0.149,0.107),UNIFORM)
		part(model,Vector3(0.137*s,0.924,-0.191),Vector3(0.111,0.043,0.023),DARK)
		var arm := Node3D.new()
		model.add_child(arm)
		arms.append(arm)
		arm.position = Vector3(0.25*s,1.346,0)
		var elbow := Vector3(s*0.067,-0.223,-0.189)
		var fist := Vector3(0.096-0.25*s,-0.061,-0.415 if s>0 else -0.53)
		spur(arm,Vector3.ZERO,elbow,0.106,0.077,DARK)
		spur(arm,elbow,fist,0.087,0.056,UNIFORM)
		spur(arm,elbow.lerp(fist,0.64),elbow.lerp(fist,0.83),0.074,0.066,ALLOY)
		part(arm,fist,Vector3(0.15,0.143,0.16),DARK,true)
		if s>0:
			# Keep both hilt sockets attached to the animated right fist.
			blade_mesh = preload("res://art/armory/fieldknife.glb").instantiate()
			arm.add_child(blade_mesh)
			blade_mesh.position = fist
			blade_mesh.rotation.x = -PI/2
			blade_mesh.hide()
			sword_hilt = Node3D.new()
			arm.add_child(sword_hilt)
			sword_hilt.position = fist
			sword_hilt.hide()
			sword_hilt.add_child(preload("res://art/armory/sabre.glb").instantiate())
		# Wrist seal, segmented gloves and shoulder identification panel.
		part(arm,elbow,Vector3(0.173,0.177,0.165),DARK,true)
		spur(arm,elbow.lerp(fist,0.23),elbow.lerp(fist,0.56),0.094,0.08,DARK)
		spur(arm,elbow.lerp(fist,0.57),elbow.lerp(fist,0.61),0.081,0.079,ENAMEL)
		for j in 3:
			part(arm,fist+Vector3(s*0.043,-0.045+j*0.029,-0.024),Vector3(0.064,0.026,0.099),UNIFORM,true)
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
	if distance>0.85 or (hp<=0 and not crawling()) or slide_left>0:
		distance = 0
	if distance>0.0001:
		stride_direction = stride_direction.lerp(flat.normalized(),minf(dt*16,1))
	stride_blend = move_toward(stride_blend,clampf(distance/maxf(dt,0.001)/(1.25 if enemy else 3.7),0,1),dt*8)
	var cadence := 3.65
	if crawling():
		stride_blend = clampf(distance/maxf(dt*CRAWL_SPEED,0.001),0,1)
		cadence = 7.0
	if enemy:
		if not is_finite(last_facing):
			# Stagger neighbors without consuming gameplay RNG.
			step = fposmod(position.x*3.1+position.z*1.7,TAU)
		if travel.length_squared()>0.85*0.85:
			last_facing = INF
			anchors.fill(Vector3.INF)
			turn_lag = 0.0
		cadence = 4.91 if species in [Species.SIPHON,Species.NEEDLEBACK] else 4.13
	step = fmod(step+distance*cadence,TAU)
	var sway := sin(step)*stride_blend
	var bounce := absf(cos(step))*stride_blend
	var pulse := sin(Time.get_ticks_msec()*0.004 + get_instance_id()%13)
	if enemy:
		animate_alien(dt,pulse)
		return
	if weapon==SWORD and not arena_blade:
		arena_blade = preload("res://art/armory/sundering.glb").instantiate()
		sword_hilt.add_child(arena_blade)
		arena_blade.hide()
	if arena_blade and arena_blade.visible!=(weapon==SWORD):
		for piece in sword_hilt.get_children():
			piece.visible = (piece==arena_blade)==(weapon==SWORD)
	sword_hilt.visible = sword_active and hp>0
	blade_mesh.visible = blade_time>0 and hp>0 and not sword_hilt.visible
	held_gun.visible = hp>0 and not sword_hilt.visible and not blade_mesh.visible
	arms[0].rotation = Vector3.ZERO
	arms[1].rotation = Vector3.ZERO
	pose_operator(dt,sway)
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
	if crawling():
		model.position.z = 0.89
		model.position.y = 0.13+0.022*bounce
		for i in 2:
			var side := -1.0 if i==0 else 1.0
			var reach := sway*side
			arms[i].rotation.x = 0.91+reach*0.18
			arms[i].rotation.y = -side*0.4
			legs[i].rotation.x = -0.04+reach*0.12
			legs[i].rotation.z = side*0.18
			shins[i].rotation.x = -0.42-reach*0.23
			boots[i].rotation.x = 0.0
		return
	model.position.z = 0.0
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

# Combat clocks are visual only. The host still resolves damage on contact.
const Impacts = preload("res://art/creatures/impacts.gd")
const HIT_DURATION := [0.27,0.22,0.34,0.20,0.36]
var hit_age := 1.0
var hit_mirror := false
var hit_pose: Array[Vector3] = []
var hit_from: Array[Vector3] = []

func update_impact(dt: float):
	if last_hp>hp:
		hit_age = 0.0
		hit_mirror = not hit_mirror
		hit_from.assign(hit_pose)
	last_hp = hp
	if hit_age>=1.0:
		return
	hit_age = minf(1.0,hit_age+dt/HIT_DURATION[species])
	var frame := hit_age*Impacts.END
	var first := floori(frame)
	var clip: Array = Impacts.CLIPS[species]
	var second := mini(Impacts.END,first+1)
	# Blend from the current pose on rapid hits, without stacking rotations.
	for j in 6:
		var idx: int = [0,2,1,4,3,5][j] if hit_mirror else j
		var angle: Vector3 = clip[first][idx].lerp(clip[second][idx],frame-first)
		if hit_mirror:
			angle *= Vector3(1,-1,-1)
		hit_pose[j] = hit_from[j].lerp(angle,smoothstep(0.0,Impacts.PEAK,frame)) if not hit_from[j].is_zero_approx() else angle
	var glow := smoothstep(0.0,1.0,frame)*(1.0-smoothstep(1.0,9.0,frame))
	brood_material.set_shader_parameter("impact",glow)

var falling := false
var fall_time := 0.0
var fall_side := 1.0
var last_hp := -1
const HIP := Vector3(0,0.848,0.044)
const STRIKE_INTERVAL := 1.12
const STING_WINDUP := 0.48
var tail: Node3D
var halo: Node3D
var eclipse: Node3D
var boss_max_hp := 0

const Strikes = preload("res://art/creatures/strikes.gd")
const RECOVERY := [0.44,0.33,0.61]
var pose_a: Array
var pose_b: Array
var pose_mix := 0.0

func sample_attack(elapsed: float):
	var frame := 0.0
	if elapsed<0:
		frame = Strikes.CONTACT*clampf(1.0+elapsed/0.55,0,1)
	elif elapsed<RECOVERY[species]:
		frame = Strikes.CONTACT+(Strikes.END-Strikes.CONTACT)*elapsed/RECOVERY[species]
	elif cooldown>0 and cooldown<0.42:
		# A repeat attack can wind up during recovery. Fade it out if chasing.
		frame = Strikes.CONTACT*(1.0-cooldown/0.42)*(1.0-stride_blend)
	var left := floori(frame)
	pose_a = Strikes.CLIPS[species][left]
	pose_b = Strikes.CLIPS[species][mini(left+1,Strikes.END)]
	pose_mix = frame-left

func joint_angle(index: int) -> Vector3:
	return pose_a[index].lerp(pose_b[index],pose_mix)

const Breach = preload("res://art/creatures/breaches.gd")
const ENTRY_LENGTH := [0.56,0.41,0.68,0.36,0.73]
var entry_vent := -1
var entry_time := 0.0
var entry_yaw := 0.0
var entry_depth := 0.0

func entry_angle(joint: int, frame: float) -> Vector3:
	var left := floori(frame)
	var clip: Array = Breach.CLIPS[species]
	return clip[left][joint].lerp(clip[mini(left+1,Breach.END)][joint],frame-left)

var contact: MeshInstance3D

func ground_contact():
	if not contact:
		return
	# Long Range has two floors at the same X/Z. Never project over the ramps.
	var gallery := absf(position.x)<12 and position.z< -15.0
	var ramp := absf(position.x)>9 and absf(position.x)<12 and position.z> -15 and position.z< -9
	var deck := 4.0 if gallery and position.y>3.5 else 0.0
	contact.visible = not ramp and absf(position.y-deck)<0.18
	if contact.visible:
		var width := 1.05 if species in [Species.ORACLE,Species.WARDEN] else 0.78
		contact.position = Vector3(0,deck+0.014-position.y,0)
		contact.scale = Vector3(width,1.0,width*0.83)

const Brace = preload("res://art/creatures/brace.gd")
var last_facing := INF
var turn_lag := 0.0
var anchors: Array[Vector3] = [Vector3.INF,Vector3.INF]
var brace_frame := 0.0

func brace_angle(joint: int) -> Vector3:
	if brace_frame<=0:
		return Vector3.ZERO
	var clip: Array = Brace.CLIPS[species]
	var index := floori(brace_frame)
	return clip[index][joint].lerp(clip[mini(index+1,Brace.END)][joint],brace_frame-index)

func update_balance(dt: float, entry: bool, elapsed: float, heavy: bool):
	# Only lag the mesh. The host's facing still defines the sting cone.
	if is_finite(last_facing):
		turn_lag += angle_difference(rotation.y,last_facing)
	last_facing = rotation.y
	turn_lag = clampf(turn_lag,-0.64,0.64)*exp(-dt*(8.0 if heavy else 13.0))
	brace_frame = 0.0
	if entry:
		turn_lag = 0.0
		return
	if elapsed<0:
		var window := STING_WINDUP if tail else 0.38
		brace_frame = Brace.END*clampf(1.0+elapsed/window,0,1)
	elif cooldown>0 and cooldown<0.42 and not tail:
		brace_frame = Brace.END*(1.0-cooldown/0.42)
	if elapsed<0.18:
		turn_lag = 0.0

func animate_alien(dt: float, pulse: float):
	ground_contact()
	var entry := entry_vent>=0
	var frame := 0.0
	if entry:
		entry_time += dt
		frame = Breach.END*minf(1.0,entry_time/ENTRY_LENGTH[species])
		# Yield to a live attack or flinch immediately.
		if frame>=Breach.END or cooldown>0 or last_hp>hp:
			entry_vent = -1
			entry = false
	var heavy := species in [Species.WARDEN,Species.ORACLE]
	var swift := species in [Species.SIPHON,Species.NEEDLEBACK]
	update_impact(dt)
	var arc := sin(step)*stride_blend
	var plant := absf(cos(step))*stride_blend
	var breath := pulse*0.018
	var elapsed := STRIKE_INTERVAL-cooldown
	update_balance(dt,entry,elapsed,heavy)
	# An initial rake, then a visible windup before the next contact.
	var duration := 0.57 if heavy else (0.29 if swift else 0.42)
	var strike := 1.0-smoothstep(0.015,duration,elapsed) if elapsed>=0 else 0.0
	var coil := smoothstep(0.0,0.21,cooldown)*(1.0-smoothstep(0.21,0.42,cooldown))
	if species==Species.HUNTER and elapsed<0:
		coil = 1.0-smoothstep(0.0,0.55,-elapsed)
	if tail:
		coil = smoothstep(0.0,0.3,STING_WINDUP+elapsed) if elapsed<0 else 0.0
		tail.rotation = Vector3(0.22*coil-0.36*strike,arc*0.09,0.04*pulse)
		tail.get_child(0).rotation.x = 0.28*coil+0.34*strike
		tail.get_child(0).get_child(0).rotation.x = 0.31*coil-0.36*strike
	var sweep := sin(PI*clampf(elapsed/duration,0.0,1.0))
	var authored := species<=Species.WARDEN
	if authored:
		sample_attack(elapsed)
	var weight := -cos(step)*stride_blend
	var bank := weight*(0.085 if heavy else 0.042) if authored else arc*(0.092 if heavy else 0.048)
	var pitch_angle := -0.06 if heavy else (-0.23 if swift else -0.115)
	pitch_angle += breath+0.14*coil-strike*(0.34 if swift else 0.23)
	var twist := arc*(0.22 if swift else 0.13)
	if authored:
		# Leave the body free to shift over the planted foot beneath the keyed strike.
		pitch_angle = (-0.055 if heavy else (-0.28 if swift else -0.12))+breath
		pitch_angle -= stride_blend*(0.10 if swift else 0.055)
		twist = arc*(0.09 if heavy else 0.19)
	var load_weight := sin(PI*brace_frame/Brace.END)*(1.0-stride_blend)
	var lean := turn_lag*(0.26 if heavy else 0.40)
	model.rotation = Vector3(pitch_angle,twist+turn_lag,bank+lean)+hit_pose[0]+brace_angle(0)*(1.0-stride_blend)
	if authored:
		model.rotation += joint_angle(0)
	var hips := HIP+Vector3(-bank*0.47,(plant-0.94*stride_blend)*(0.094 if heavy else 0.085)-0.052*strike,0)
	if authored:
		hips.x = weight*(0.06 if heavy else 0.035)
		hips.y -= 0.048*coil
	hips.x -= 0.25*lean
	hips.y -= 0.075*absf(turn_lag)+load_weight*(0.11 if tail else 0.055)
	hips.z += 0.08*load_weight
	# Absorb a hit through the knees as the chest recoils. Scale from
	# the blended pose so automatic fire cannot accumulate displacement.
	if hit_age<1.0:
		var sink := minf(hit_pose[0].length(),0.45)*(0.10 if heavy else 0.17)
		hips += Vector3(-hit_pose[0].z*0.11,-sink,sink*0.65)
	if entry:
		var emerge := smoothstep(0.0,Breach.PLANT,frame)
		var face := Basis(Vector3.UP,angle_difference(rotation.y,entry_yaw))
		model.rotation += entry_angle(0,frame)
		model.basis = Basis.IDENTITY.slerp(face,1.0-emerge)*model.basis
		hips += face.z*(entry_depth+0.18)*(1.0-emerge)
		hips.y += 0.17*(1.0-emerge)-0.21*sin(PI*smoothstep(2,15,frame))
	model.position = hips-model.basis*HIP
	if halo:
		# Keep the eye socket aligned with its separate hit shape during lunges.
		halo.transform = model.transform.affine_inverse()
		eclipse.sync_visual()
	skull.rotation = Vector3(-pitch_angle*0.63+0.15*coil-0.22*sweep,-twist*0.66,0.04*pulse-bank)
	if authored:
		skull.rotation = Vector3(-pitch_angle*0.7,-twist*0.8,0.04*pulse-bank)+joint_angle(5)
	if entry:
		skull.rotation += entry_angle(5,frame)
		if tail:
			tail.rotation.x += 0.82*(1.0-smoothstep(2,15,frame))
	skull.rotation += hit_pose[5]+brace_angle(5)*(1.0-stride_blend)
	skull.rotation -= Vector3(0,turn_lag*0.85,lean*0.65)
	brood_material.set_shader_parameter("flare",0.1*pulse+0.57*coil)
	skull.position.z = -0.18-(0.22 if swift else 0.08)*strike
	for i in 2:
		var side := 1.0 if i else -1.0
		var swing := arc*side
		var lift := maxf(0,cos(step)*side)*stride_blend
		mandibles[i].rotation.z = side*(0.13+0.08*pulse+0.43*coil+0.31*strike-0.13*sweep+0.21*sin(hit_age*PI))
		if entry:
			lift = maxf(lift,(1.0-smoothstep(1,8+5*i,frame))*2.35)
		place_foot(i,asin(clampf(sin(step)*side,-1,1))*2/PI*stride_blend,lift)
		if authored:
			var follow := sin(step-0.67)*side*stride_blend
			var carry := -0.38 if heavy else (-0.23 if swift else -0.12)
			var pump := 0.22 if heavy else (0.58 if swift else 0.40)
			arms[i].rotation = Vector3(carry-pump*swing,0.08*follow,side*(0.17+0.07*plant))+joint_angle(1+i)
			forearms[i].rotation = Vector3(0.055*pulse-0.2*follow,side*0.045*plant,0)+joint_angle(3+i)
		else:
			forearms[i].rotation = Vector3(0.08*pulse-0.14*swing+0.44*coil-0.32*strike-0.26*sweep,side*(0.14*coil-0.26*sweep),0)
			if heavy:
				arms[i].rotation = Vector3(-0.46-0.18*swing+1.38*coil+0.69*strike-0.62*sweep,side*(0.34*strike-0.22*coil),side*(0.19+0.35*coil))
			else:
				arms[i].rotation = Vector3(-0.31-0.39*swing+0.51*strike,side*(0.56*strike-0.44*coil),side*(0.23+0.18*plant))
		if entry:
			arms[i].rotation += entry_angle(1+i,frame)
			forearms[i].rotation += entry_angle(3+i,frame)
		arms[i].rotation += hit_pose[1+i]+brace_angle(1+i)*(1.0-stride_blend)
		forearms[i].rotation += hit_pose[3+i]+brace_angle(3+i)*(1.0-stride_blend)

const Falls = preload("res://art/creatures/falls.gd")
const Reversals = preload("res://art/creatures/reversals.gd")
var reverse_fall := false
var fall_push := Vector3.ZERO

func direct_fall(direction: Vector3, id: int):
	var flat := Vector3(direction.x,0,direction.z).normalized()
	var local := basis.inverse()*flat
	var side := absf(local.x)>0.12
	fall_side = signf(local.x) if side else (1.0 if id%2 else -1.0)
	# Needleback rolls over the shoulder opposite its positive Euler roll.
	if species==Species.NEEDLEBACK and side:
		fall_side *= -1.0
	fall_push = local*(0.18 if species in [Species.WARDEN,Species.ORACLE] else 0.32)
	if species in [Species.SIPHON,Species.WARDEN]:
		reverse_fall = local.z>0.35
	else:
		reverse_fall = local.z< -0.35

const FALL_LENGTH := [0.69,0.53,0.86,0.5,0.94]
var fall_start: Array[Basis] = []
var start_hip: Vector3
var start_crown: Transform3D
var start_tail: Vector3

func fall_joint(index: int, frame: float, blend: float) -> Basis:
	var clip: Array = Reversals.CLIPS[species] if reverse_fall else Falls.CLIPS[species]
	var left := floori(frame)
	var slot: int = [0,2,1,4,3,5][index] if fall_side<0 else index
	var angle: Vector3 = clip[left][slot].lerp(clip[mini(left+1,Falls.END)][slot],frame-left)
	angle *= Vector3(1,fall_side,fall_side)
	return fall_start[index].slerp(Basis.from_euler(angle),blend)

func collapse(dt: float) -> bool:
	if fall_start.is_empty():
		brood_material.set_shader_parameter("impact",0.0)
		start_hip = model.transform*HIP
		for joint in [model,arms[0],arms[1],forearms[0],forearms[1],skull]:
			fall_start.append(joint.basis)
		for i in 2:
			fall_start.append(model.basis*legs[i].basis)
			fall_start.append(shins[i].basis)
			fall_start.append(feet[i].basis)
			fall_start.append(mandibles[i].basis)
		if eclipse:
			eclipse.hide()
			start_crown = halo.transform
		if tail:
			start_tail = tail.rotation
	fall_time += dt
	var t := minf(1.0,fall_time/FALL_LENGTH[species])
	var frame := t*Falls.END
	var blend := smoothstep(0,0.15,fall_time)
	var land := smoothstep(0.12,Falls.LAND,frame)
	var bounce := sin(PI*smoothstep(Falls.LAND,Falls.END,frame))
	var kneel := smoothstep(0.0,8.0,frame)
	var forward := species in [Species.WARDEN,Species.SIPHON]
	if reverse_fall:
		forward = not forward
	var lateral := species==Species.NEEDLEBACK and not reverse_fall
	var drop := land
	if species==Species.WARDEN:
		drop = 0.65*kneel+0.35*smoothstep(11,15,frame)
	elif species==Species.ORACLE:
		drop = smoothstep(7,15,frame)
	var hips := start_hip.lerp(HIP,blend)
	hips.y += -0.59*drop+0.044*bounce
	if forward:
		hips.y += (0.19 if species==Species.SIPHON else 0.15)*smoothstep(7,15,frame)
	hips.z += (-0.28 if forward else 0.21)*land
	hips.x += fall_side*(-0.26 if lateral else 0.09)*land
	hips += fall_push*smoothstep(0,10,frame)
	model.basis = fall_joint(0,frame,blend)
	model.position = hips-model.basis*HIP
	skull.basis = fall_joint(5,frame,blend)
	if eclipse:
		halo.transform = start_crown.interpolate_with(Transform3D.IDENTITY,smoothstep(4,14,frame))
	if tail:
		tail.rotation = start_tail.lerp(Vector3(0.85*land,fall_side*0.6,0),smoothstep(2,19,frame))
	for i in 2:
		var side := 1.0 if i else -1.0
		arms[i].basis = fall_joint(1+i,frame,blend)
		forearms[i].basis = fall_joint(3+i,frame,blend)
		# Counter-rotate at the pelvis so legs trail the torso, even in a side roll.
		var thigh := 0.0
		var knee := -0.38*drop
		if forward:
			thigh = 0.58*kneel-1.59*smoothstep(7,16,frame)
			knee = -1.25*kneel+0.91*smoothstep(8,19,frame)
		else:
			# Solve each trailing ankle separately as the hips roll sideways.
			var limb := shins[i].position+Basis(Vector3.RIGHT,knee)*feet[i].position
			var height := (model.transform*legs[i].position).y-0.10
			thigh = atan2(limb.z,-limb.y)+acos(clampf(height/Vector2(limb.y,limb.z).length(),-1,1))
		var offset := 6+4*i
		var leg_pose := Basis.from_euler(Vector3(thigh,0,side*0.22*land))
		legs[i].basis = model.basis.inverse()*fall_start[offset].slerp(leg_pose,blend)
		shins[i].basis = fall_start[offset+1].slerp(Basis(Vector3.RIGHT,knee),blend)
		feet[i].basis = fall_start[offset+2].slerp(Basis(Vector3.RIGHT,-0.38*land),blend)
		mandibles[i].basis = fall_start[offset+3].slerp(Basis(Vector3.BACK,side*(0.43-0.38*land)),blend)
	brood_material.set_shader_parameter("life",1.0-smoothstep(0.12,0.8,t))
	var sink := smoothstep(0.95,1.44,fall_time)
	if contact and contact.visible:
		contact.position.x = hips.x
		contact.position.z = hips.z
		contact.scale = Vector3(0.83,1.0,0.68+land*0.65)*maxf(0.01,1.0-sink)
	model.position.y -= 1.6*sink
	return sink>=1.0

const CRAWL_SPEED := 1.05
const SPRINT_SPEED := 6.35
const STAMINA_REGEN := 1.32

func crawling() -> bool:
	return hp<=0 and bleed_left>0 and not dead

func walk(dt: float):
	var dir := basis * Vector3(move.x,0,move.y)
	var low := bool(buttons & CROUCH) or crawling()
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
			stamina = minf(4,stamina+dt*STAMINA_REGEN)
	if stamina<=0:
		exhausted = true
	eye = move_toward(eye,0.79 if slide_left>0 else (1.02 if crouched else 1.57),dt*5)
	var height := 0.83 if crawling() else eye+0.28
	if not is_equal_approx(collider.shape.height,height):
		collider.shape.height = height
		collider.position.y = height/2
	var speed := SPRINT_SPEED if sprinting else (2.05 if crouched else 3.9)
	if slide_left>0:
		dir = slide_dir
		speed = 3.0+9.5*slide_left
	if hp<=0:
		speed = CRAWL_SPEED if crawling() else 0.0
	velocity.x = dir.x*speed
	velocity.z = dir.z*speed
	if is_on_floor() and hp>0 and buttons & JUMP and not crouched:
		velocity.y = 6.7
	else:
		velocity.y = -1.0 if is_on_floor() else velocity.y-24*dt
	move_and_slide()

func pack() -> Array:
	return [position,rotation.y,hp,points,kills,slot,guns,magazines,tiers,offer,quality,shots,hit,reload_time,hurt,patches,patch_time,blade_time,stamina,eye,slide_left,slide_dir,recovery,exhausted,crouched,sprinting,reserves,refills,infinite_time,sword_time,max_ammo_notice,shield,shield_delay,bleed_left,revive_progress,dead,rescuer_id,mods,suited,grenades,evolved,evo_charge]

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
	bleed_left = s[33]
	revive_progress = s[34]
	dead = s[35]
	rescuer_id = s[36]
	mods = s[37]
	suited = s[38]
	grenades = s[39] if s.size()>39 and s[39] is int else -1
	evolved = s[40] if s.size()>40 and s[40] is Array else [false,false]
	evo_charge = s[41] if s.size()>41 and s[41] is Array else [0,0]
	collision_layer = 0 if dead else 2

var skull: Node3D
var mandibles: Array[Node3D] = []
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

const BROOD = [preload("res://art/creatures/hunter.glb"),preload("res://art/creatures/siphon.glb"),preload("res://art/creatures/warden.glb"),preload("res://art/creatures/needleback.glb"),preload("res://art/creatures/oracle.glb")]
const SHELL_COLORS = [Color("384758"),Color("1d4a51"),Color("4c3a54"),Color("615478"),Color("514964")]
const TISSUE_COLORS = [Color("4c2126"),Color("21505c"),Color("461f37"),Color("341d4f"),Color("422a4f")]
const SIGNAL_COLORS = [Color("ff6818"),Color("24edff"),Color("ff38ab"),Color("ee68ff"),Color("ff45aa")]
var brood_material: ShaderMaterial
var forearms: Array[Node3D] = []
var feet: Array[Node3D] = []

func specialize(kind: int):
	if brood_material and species==kind:
		return
	if brood_material:
		model.get_child(0).free()
		tail = null
		halo = null
		if eclipse:
			eclipse.free()
			eclipse = null
			get_node("EyeHit").free()
	species = kind
	last_hp = -1
	hit_age = 1.0
	hit_pose.resize(6)
	hit_pose.fill(Vector3.ZERO)
	var rig: Node3D = BROOD[kind].instantiate()
	model.add_child(rig)
	var body := rig.get_node("Body")
	skull = body.get_node("Skull")
	if kind==Species.NEEDLEBACK:
		tail = body.get_node("Tail")
	elif kind==Species.ORACLE:
		halo = body.get_node("Halo")
		var eye_hit := CollisionShape3D.new()
		eye_hit.name = "EyeHit"
		eye_hit.shape = SphereShape3D.new()
		eye_hit.shape.radius = 0.36
		eye_hit.position = Vector3(0,2.43,-0.17)
		add_child(eye_hit)
		eclipse = preload("res://eclipse.gd").new()
		add_child(eclipse)
	mandibles.assign([skull.get_node("JawL"),skull.get_node("JawR")])
	arms = [body.get_node("ArmL"),body.get_node("ArmR")]
	legs.assign([body.get_node("LegL"),body.get_node("LegR")])
	forearms.assign([arms[0].get_node("ForearmL"),arms[1].get_node("ForearmR")])
	shins.assign([legs[0].get_node("ShinL"),legs[1].get_node("ShinR")])
	feet.assign([shins[0].get_node("FootL"),shins[1].get_node("FootR")])
	brood_material = ShaderMaterial.new()
	brood_material.shader = preload("res://art/creatures/brood.gdshader")
	brood_material.set_shader_parameter("hide_map",preload("res://art/chitin.webp"))
	brood_material.set_shader_parameter("shell",SHELL_COLORS[kind])
	brood_material.set_shader_parameter("tissue",TISSUE_COLORS[kind])
	brood_material.set_shader_parameter("signal_color",SIGNAL_COLORS[kind])
	for part_mesh in rig.find_children("*","MeshInstance3D"):
		part_mesh.material_override = brood_material

# Roll the leg plane toward the support ankle. Offset the bind
# angles so the sole stays level even as the chest pitches into a strike.
func place_foot(i: int, swing: float, lift: float):
	var thigh := legs[i]
	var calf := shins[i]
	var hip := model.transform*thigh.position
	var stride := 0.32 if species in [Species.SIPHON,Species.NEEDLEBACK] else 0.38
	# Hold the support ankle in world space until toe-off. Release on a
	# stop, vent exit or an unreachable step instead of stretching a limb.
	var offset := Vector3(0,0,-hip.z-stride*swing)
	if lift>0.001 or stride_blend<0.72 or entry_vent>=0:
		anchors[i] = Vector3.INF
	else:
		if not anchors[i].is_finite():
			anchors[i] = transform*(hip+offset)
		var planted := transform.inverse()*anchors[i]-hip
		planted.y = 0
		if absf(planted.x)>0.24 or absf(planted.z)>stride+0.085:
			anchors[i] = Vector3.INF
		else:
			offset = planted
	var forward := -offset.z
	var drop := hip.y-0.083-lift*(0.105 if species in [Species.WARDEN,Species.ORACLE] else 0.155)
	var roll := atan2(offset.x,drop)
	drop = Vector2(offset.x,drop).length()
	var reach := clampf(Vector2(forward,drop).length(),0.36,0.85)
	const UPPER := 0.37643
	const LOWER := 0.47675
	var bend := acos(clampf((reach*reach-UPPER*UPPER-LOWER*LOWER)/(2*UPPER*LOWER),-1,1))
	var angle := atan2(forward,drop)+atan2(LOWER*sin(bend),UPPER+LOWER*cos(bend))
	var upper_rotation := angle-atan2(0.203,0.317)
	var lower_rotation := angle-bend+atan2(0.163,0.448)
	thigh.basis = model.basis.inverse()*Basis(Vector3.BACK,roll)*Basis(Vector3.RIGHT,upper_rotation)
	calf.rotation.x = lower_rotation-upper_rotation
	feet[i].basis = Basis(Vector3.RIGHT,-lower_rotation)*Basis(Vector3.BACK,-roll)*Basis(Vector3.RIGHT,-0.34*lift)
