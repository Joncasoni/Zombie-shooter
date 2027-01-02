extends RefCounted

# Place each exported module in a few shared draw calls. A private seed keeps
# scenery from advancing the match's weapon, drop and navigation RNGs.
var modules := {"Frame":[],"Slide":[],"Magazine":[],"Pump":[]}
var rng := RandomNumberGenerator.new()

func scatter(kind: String, count: int, radius: float, width: float, height: float):
	for i in count:
		var angle := TAU*(i+rng.randf_range(-0.36,0.36))/count
		var point := Vector3(sin(angle),0,cos(angle))*radius*rng.randf_range(0.9,1.12)
		var scale := width*rng.randf_range(0.62,1.26)
		if absf(point.x)<34 and point.z>-26 and point.z<36: continue
		var rise := height*rng.randf_range(0.4,1.34)
		# Keep a valley open beneath the rising sun.
		if point.z>0 and absf(point.x/point.z+0.36)<0.20:
			rise *= 0.27
		# Keep the foreground from covering the planet's lower limb.
		if point.z>0 and point.x>0 and kind!="Magazine":
			rise *= lerpf(0.48,1.0,smoothstep(0.12,0.57,absf(point.x/point.z-0.22)))
		point.y = -0.15
		var yaw := rng.randf_range(-PI,PI)
		modules[kind].append(Transform3D(Basis(Vector3.UP,yaw).scaled_local(Vector3(scale,rise,scale)),point))

func build(station: Node3D, env: Environment):
	# Outside the collision perimeter. Leave the sunrise and the ringed planet clear.
	mount_array(station,Vector3(45,-0.15,55),1.0,0.32)
	mount_array(station,Vector3(51,-0.15,-11),0.82,2.34)
	mount_array(station,Vector3(-57,-0.15,12),1.08,-1.24)
	advance(0.0,false)
	var sky := Sky.new()
	var paint := ShaderMaterial.new()
	paint.shader = preload("res://skyline.gdshader")
	sky.sky_material = paint
	sky.radiance_size = Sky.RADIANCE_SIZE_128
	env.sky = sky
	env.background_mode = Environment.BG_SKY
	env.fog_sky_affect = 0.0
	env.fog_density = 0.007
	var ground := MeshInstance3D.new()
	var deck := PlaneMesh.new()
	deck.size = Vector2(880,880)
	var dust := StandardMaterial3D.new()
	dust.albedo_color = Color("986952")
	dust.albedo_texture = preload("res://art/cast.webp")
	dust.uv1_scale = Vector3(74,74,1)
	dust.roughness = 0.93
	dust.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS_ANISOTROPIC
	deck.material = dust
	ground.mesh = deck
	ground.position.y = -0.15
	ground.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	station.add_child(ground)
	horizon(station)
	rng.seed = 619
	scatter("Frame",32,255,51,39)
	scatter("Frame",19,152,26,19)
	scatter("Slide",18,105,11,14)
	scatter("Pump",11,87,14,9)
	scatter("Magazine",71,59,5,2.6)
	scatter("Magazine",106,46,1.4,0.83)
	scatter("Magazine",183,42,0.46,0.38)
	var source := preload("res://art/armory/mesa.glb").instantiate()
	for piece in source.get_children():
		if not piece is MeshInstance3D:
			continue
		var poses: Array = modules[String(piece.name).get_slice("_",0)]
		var batch := MultiMesh.new()
		batch.transform_format = MultiMesh.TRANSFORM_3D
		batch.mesh = piece.mesh
		batch.instance_count = poses.size()
		for i in poses.size():
			batch.set_instance_transform(i,poses[i]*piece.transform)
		var node := MultiMeshInstance3D.new()
		node.multimesh = batch
		if String(piece.name).begins_with("Magazine_"):
			node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON
		else:
			node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		station.add_child(node)
	source.free()

const UPLINK := preload("res://art/uplink.glb")
var arrays: Array[Node3D] = []
var bearings: Array[float] = []
var tracking := 0.0
var sweep := 0.0

func mount_array(station: Node3D, pos: Vector3, size: float, bearing: float):
	var rig := UPLINK.instantiate() as Node3D
	station.add_child(rig)
	rig.position = pos
	rig.scale = Vector3.ONE*size
	for piece in rig.get_children():
		piece.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		piece.visibility_range_end = 118
	arrays.append(rig)
	bearings.append(bearing)

func advance(dt: float, powered: bool):
	tracking = move_toward(tracking,1.0 if powered else 0.0,dt*0.5)
	sweep = fmod(sweep+tracking*dt*0.31,TAU)
	for i in arrays.size():
		var phase := sweep+i*2.07
		var yaw := bearings[i]+0.51*sin(phase)
		var elevation := 0.26+tracking*(0.35+0.16*cos(phase))
		var rig := arrays[i]
		rig.get_node("Fork").rotation.y = yaw
		rig.get_node("Dish").rotation = Vector3(elevation,yaw,0)

# The south-east deck corner lies at radius 46.7. Keep even the closest
# drift beyond it, with no new collision, particles or per-frame scripts.
func horizon(station: Node3D):
	var rim := preload("res://art/caldera.glb").instantiate()
	rim.name = "Caldera"
	station.add_child(rim)
	var stone := ShaderMaterial.new()
	stone.shader = preload("res://caldera.gdshader")
	stone.set_shader_parameter("mineral",preload("res://art/cast.webp"))
	var ledge := rim.get_child(0) as MeshInstance3D
	ledge.material_override = stone
	ledge.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var sheet := CylinderMesh.new()
	sheet.top_radius = 53
	sheet.bottom_radius = 53
	sheet.height = 6
	sheet.cap_top = false
	sheet.cap_bottom = false
	sheet.radial_segments = 96
	sheet.rings = 1
	var wind := ShaderMaterial.new()
	wind.shader = preload("res://drift.gdshader")
	wind.set_shader_parameter("billow",preload("res://art/cast.webp"))
	wind.render_priority = -2
	var drift := MeshInstance3D.new()
	drift.name = "RimDust"
	drift.mesh = sheet
	drift.material_override = wind
	drift.position.y = 2.8
	drift.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	station.add_child(drift)
