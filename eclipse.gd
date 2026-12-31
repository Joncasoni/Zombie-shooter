extends Node3D
# The host locks the creature's yaw at the start of a cast. The replicated
# countdown and that yaw are sufficient to reconstruct the entire fan.
const CHARGE := 1.35
const SWEEP := 1.60
const REST := 6.5
const HALF_ARC := deg_to_rad(28.0)
const REACH := 15.0
const EYE := Vector3(0,2.43,0.037)
# Just below a cargo case's lip, just above a crouching player's head.
const CHEST := Vector3(0,1.315,0)
var phase := 0.0
var cooldown := 2.5
var struck := {}
var lines: Array[MeshInstance3D] = []
var iris := MeshInstance3D.new()

func _ready():
	visible = false
	for i in 5:
		var line := MeshInstance3D.new()
		var shaft := CylinderMesh.new()
		shaft.radial_segments = 8
		shaft.rings = 1
		shaft.height = 1
		shaft.top_radius = 1
		shaft.bottom_radius = 1
		line.mesh = shaft
		light_mesh(line, [Color("ff7535"),Color("ff7535"),Color("ff4863"),Color("ff4164"),Color("fff3c3")][i])
		lines.append(line)
	iris.mesh = SphereMesh.new()
	light_mesh(iris,Color("fff3c3"))
	iris.position = EYE+Vector3.FORWARD*0.44

func light_mesh(piece: MeshInstance3D, tint: Color):
	var paint := StandardMaterial3D.new()
	paint.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	paint.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
	paint.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	paint.albedo_color = tint
	piece.material_override = paint
	piece.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(piece)

func endpoint(angle: float) -> Vector3:
	var end := CHEST+Vector3.FORWARD.rotated(Vector3.UP,angle)*REACH
	var ray := PhysicsRayQueryParameters3D.create(to_global(CHEST),to_global(end),1)
	var hit := get_world_3d().direct_space_state.intersect_ray(ray)
	return end if hit.is_empty() else to_local(hit.position)

func angle_now() -> float:
	return lerpf(HALF_ARC,-HALF_ARC,1.0-minf(phase/SWEEP,1.0))

func tick(dt: float, prey: Node3D, live: Array) -> bool:
	var boss = get_parent()
	if boss.hp<=0 or boss.falling:
		phase = 0
		visible = false
		return false
	if phase<=0:
		cooldown = maxf(0,cooldown-dt)
		if cooldown>0 or not prey:
			return false
		var offset := prey.global_position-global_position
		if offset.length()>REACH or absf(offset.y)>0.5 or offset.length_squared()<0.01:
			return false
		var aim := PhysicsRayQueryParameters3D.create(to_global(CHEST),prey.global_position+CHEST,1)
		if not get_world_3d().direct_space_state.intersect_ray(aim).is_empty():
			return false
		boss.rotation.y = atan2(-offset.x,-offset.z)
		phase = CHARGE+SWEEP
		cooldown = REST
		struck.clear()
		boss.velocity = Vector3.ZERO
		boss.path_time = 0
		return true
	phase = maxf(0,phase-dt)
	if phase<=SWEEP:
		var end := endpoint(angle_now())
		for player in live:
			if player.hp<=0 or player.crouched or struck.has(player.get_instance_id()):
				continue
			var pos := to_local(player.global_position)
			if pos.y>CHEST.y or pos.y+player.eye+0.28<CHEST.y:
				continue
			pos.y = CHEST.y
			var close := Geometry3D.get_closest_point_to_segment(pos,CHEST,end)
			if pos.distance_to(close)>0.37:
				continue
			# Check the target itself as well as the beam axis at wall edges.
			var ray := PhysicsRayQueryParameters3D.create(to_global(CHEST),to_global(pos),1)
			if not get_world_3d().direct_space_state.intersect_ray(ray).is_empty():
				continue
			struck[player.get_instance_id()] = true
			player.take_hit(34)
			if player.hp==0:
				player.down(45.0 if boss.get_parent().players.size()>1 else 0.0)
	return true

func segment(index: int, start: Vector3, end: Vector3, radius: float):
	var delta := end-start
	var length := delta.length()
	lines[index].visible = length>0.001
	if length>0.001:
		var basis_y := Basis(Quaternion(Vector3.UP,delta/length))
		lines[index].transform = Transform3D(basis_y.scaled_local(Vector3(radius,length,radius)),(start+end)*0.5)

func sync_visual():
	var boss = get_parent()
	visible = phase>0 and boss.hp>0 and not boss.falling
	if not visible:
		return
	var warning := phase>SWEEP
	var charge := clampf((CHARGE+SWEEP-phase)/CHARGE,0,1)
	iris.scale = Vector3.ONE*(0.09+charge*0.21+0.022*sin(phase*30))
	for i in 2:
		lines[i].visible = warning
		if warning:
			segment(i,CHEST,endpoint(HALF_ARC if i else -HALF_ARC),0.009)
	var end := endpoint(angle_now())
	# The eye feeds a horizontal sheet at chest height, leaving room to duck.
	var focus := CHEST.lerp(end,minf(1.0,0.53/maxf(0.001,end.distance_to(CHEST))))
	segment(2,iris.position,focus,0.008+charge*0.023)
	segment(3,focus,end,0.014+charge*0.012 if warning else 0.066)
	lines[4].visible = not warning
	if not warning:
		segment(4,focus,end,0.024)
