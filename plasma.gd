extends Node3D

const COLORS = [Color("36e8ff"),Color("68ffa4"),Color("ff953f"),Color("ff677b"),Color("98a4ff"),Color("ff7b42"),Color("efee68"),Color("cc6aff"),
	Color("5fe4ff"),Color("ff5929"),Color("3bffba"),Color("c583ff")]
const Actor = preload("res://actor.gd")
const SPEED = 48.0
const BLAST_RADIUS := 4.2
const ARROW_GRAVITY := 7.5
# Order matches Actor.WEAPONS. Distance is measured from the shot origin
# to the ray contact, independently for every pellet. Later stages keep full damage.
const FALLOFF_START := [12.0,15.0,6.0,10.0,30.0,8.0,22.0,20.0]
const DAMAGE_FLOOR := [0.65,0.60,0.30,0.45,0.85,0.40,0.75,0.70]

static func range_factor(gun: int, distance: float) -> float:
	if gun<0 or gun>=FALLOFF_START.size():
		return 1.0
	var start: float = FALLOFF_START[gun]
	var fraction := clampf((distance-start)/start,0.0,1.0)
	return lerpf(1.0,DAMAGE_FLOOR[gun],fraction)

var speed := SPEED
var age := 0.0

static func projectile_speed(gun: int) -> float:
	match gun:
		Actor.SNIPER: return 175.0
		Actor.CANNON: return 16.0
		Actor.BOW: return 37.0
	return SPEED
var shooter: CharacterBody3D
var origin: Vector3
var direction: Vector3
var damage: float
var pistol: bool
var pvp := false
var evolved := false
var charged := false
var pierced: Array[RID] = []
var initial_power := 0.0
const EvoFX = preload("res://evo_fx.gd")
var weapon_id: int
var number: int
var travelled := 0.0
var faded := false
var life := 0.11
var light: OmniLight3D
const Discharge = preload("res://discharge.gd")
var wake: MeshInstance3D
var sparks: MeshInstance3D
var wave: MeshInstance3D
var primary := false
var flight_scale := Vector3.ONE
var streak := Node3D.new()
var offset: Vector3
var color: Color

func rod(parent: Node3D, size: Vector3, tint: Color, opacity: float) -> MeshInstance3D:
	var part := MeshInstance3D.new()
	var shape := SphereMesh.new()
	shape.radial_segments = 8
	shape.rings = 4
	part.mesh = shape
	part.scale = size*Vector3(1,0.5,1)
	var mat := StandardMaterial3D.new()
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.albedo_color = Color(tint,opacity)
	if opacity<1:
		mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		mat.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
	mat.emission_enabled = true
	mat.emission = tint
	mat.emission_energy_multiplier = 1.6
	part.material_override = mat
	part.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	parent.add_child(part)
	return part

func launch(owner_actor: CharacterBody3D, start: Vector3, ray: Vector3, muzzle: Vector3, gun: int, power: float, shot: int, main: bool):
	origin = start
	shooter = owner_actor
	weapon_id = gun
	speed = projectile_speed(gun)
	direction = ray.normalized()
	damage = power
	number = shot
	pistol = gun==0
	primary = main
	offset = muzzle
	position = start+muzzle
	var enhanced := evolved and not pvp and gun<EvoFX.TINT.size()
	color = EvoFX.TINT[gun] if enhanced else COLORS[gun]
	add_child(streak)
	look_at(position+direction,Vector3.UP)
	rod(streak,Vector3(0.042,0.042,0.49),Color.WHITE,1)
	rod(streak,Vector3(0.092,0.092,0.8),color,0.72)
	rod(streak,Vector3(0.17,0.17,1.1),color,0.21)
	wake = Discharge.part(self,"Wake",color)
	wake.hide()
	if gun==Actor.CANNON:
		streak.scale = Vector3(5.2,5.2,0.74)
		rod(streak,Vector3(0.087,0.087,0.55),Color("ffba55"),0.88)
	elif gun==Actor.BOW:
		streak.scale = Vector3(0.5,0.5,1.25)
	if enhanced:
		EvoFX.decorate(streak,gun,main)
	# Grow the luminous envelope after it clears the barrel. Full scale at
	# spawn would put the back of the cannon bolt inside the camera.
	flight_scale = streak.scale
	streak.visible = false
	if main:
		light = OmniLight3D.new()
		light.light_color = color
		light.omni_range = 2.4
		light.light_energy = 3.0
		add_child(light)

func step(dt: float) -> Dictionary:
	if faded:
		life -= dt
		var lifetime := 0.42 if weapon_id==Actor.CANNON else 0.11
		var t := clampf(1.0-life/lifetime,0.0,1.0)
		var radius := 0.24+0.9*(1.0-pow(1.0-t,2.0))
		sparks.scale = Vector3.ONE*radius*(3.1 if weapon_id==Actor.CANNON else (1.0 if primary else 0.46))
		sparks.position.y -= dt*t*2.3
		sparks.material_override.set_shader_parameter("energy",1.0-t)
		if wave:
			wave.scale = Vector3.ONE*(0.08+t*(BLAST_RADIUS if weapon_id==Actor.CANNON else 0.44))
			wave.material_override.set_shader_parameter("energy",1.0-t)
		if weapon_id==Actor.CANNON:
			streak.scale = Vector3.ONE*BLAST_RADIUS*smoothstep(0,0.22,0.42-life)
			streak.visible = life>0.04
		else:
			streak.scale = Vector3.ONE*maxf(0.01,life*8)
		if light:
			light.light_energy = maxf(0.0,life*35)
		if life<=0:
			queue_free()
		return {}
	var start := origin+direction*travelled
	age += dt
	travelled += dt*speed
	var end := origin+direction*travelled
	if weapon_id==Actor.BOW:
		start.y -= 0.5*ARROW_GRAVITY*(age-dt)*(age-dt)
		end.y -= 0.5*ARROW_GRAVITY*age*age
		look_at(position+(end-start),Vector3.UP)
	var q := PhysicsRayQueryParameters3D.create(start,end,3 if pvp else 5)
	if not pierced.is_empty():
		q.exclude = pierced
	if pvp and is_instance_valid(shooter):
		q.exclude = [shooter.get_rid()]
	var result := get_world_3d().direct_space_state.intersect_ray(q)
	position = end+offset*maxf(0.0,1-travelled/4)
	streak.visible = travelled>0.55
	streak.scale = flight_scale*maxf(0.001,smoothstep(0.48,1.75,travelled))
	if light:
		light.light_energy = 3.0*smoothstep(0.52,1.8,travelled)
	wake.visible = travelled>0.8
	var width := (2.8 if weapon_id==Actor.CANNON else (1.0 if primary else 0.52))
	wake.scale = Vector3(width,width,minf(Discharge.TRAIL[weapon_id],maxf(0.01,travelled-0.65)))
	# Use the last point on the curved trajectory for the tail of the wake.
	var tail_distance := maxf(0.65,travelled-wake.scale.z)
	var tail := origin+direction*tail_distance+offset*maxf(0.0,1.0-tail_distance/4.0)
	if weapon_id==Actor.BOW:
		tail.y -= 0.5*ARROW_GRAVITY*pow(tail_distance/speed,2.0)
	if wake.visible:
		var tangent := position-tail
		var up_axis := Vector3.RIGHT if absf(tangent.normalized().y)>0.97 else Vector3.UP
		wake.global_basis = Basis.looking_at(tangent,up_axis).rotated(tangent.normalized(),age*12.0).scaled_local(Vector3(width,width,tangent.length()))
	if not result.is_empty():
		# Apply once before the host resolves headshots and rounds damage.
		if pierced.is_empty():
			initial_power = damage
		damage = initial_power*range_factor(weapon_id,origin.distance_to(result.position))
		if evolved and weapon_id==4 and result.collider is Actor and pierced.size()<3:
			pierced.append(result.rid)
			travelled = origin.distance_to(result.position)
			position = result.position
			return result
		wake.hide()
		position = result.position+result.normal*0.04
		faded = true
		streak.queue_free()
		streak = Node3D.new()
		add_child(streak)
		if weapon_id==Actor.CANNON:
			life = 0.42
			rod(streak,Vector3.ONE*2.0,color,0.095)
			rod(streak,Vector3.ONE*0.76,Color("ffb64c"),0.24)
			if light:
				light.omni_range = 7.0
		rod(streak,Vector3.ONE*0.36,color,0.57)
		var normal: Vector3 = result.normal
		if normal.is_zero_approx():
			normal = -direction
		var up := Vector3.RIGHT if absf(normal.y)>0.97 else Vector3.UP
		sparks = Discharge.part(self,"Sparks",color)
		sparks.global_basis = Basis.looking_at(normal,up)
		sparks.rotate_object_local(Vector3.FORWARD,number*2.4)
		sparks.scale = Vector3.ONE*(0.32 if primary else 0.15)
		if light:
			light.position = basis.inverse()*normal*0.18
			light.light_energy = 6.5
			wave = Discharge.part(self,"Wave",color)
			wave.global_basis = Basis.looking_at(normal,up)
			wave.scale = Vector3.ONE*0.08
	elif travelled>65:
		queue_free()
	return result
