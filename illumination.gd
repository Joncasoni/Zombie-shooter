extends RefCounted

const EMERGENCY := Color("ff8137")
const LIVE := Color("61f9e4")
var active := -1
var current := ShaderMaterial.new()
var elapsed := 0.0

func _init():
	current.shader = preload("res://bus.gdshader")

var grid: Array[Callable] = []
var emergency_finish: ShaderMaterial
var profile: Mesh

func connect_grid(fixture: MeshInstance3D, light: OmniLight3D, tint: Color, energy: float):
	var finish := fixture.material_override
	if not emergency_finish:
		emergency_finish = finish.duplicate()
		emergency_finish.set_shader_parameter("light_color",EMERGENCY)
	grid.append(func(on: bool):
		fixture.material_override = finish if on else emergency_finish
		light.light_color = tint if on else EMERGENCY
		light.light_energy = energy if on else 1.05
	)

func set_power(on: bool):
	if active == int(on):
		return
	active = int(on)
	elapsed = 0.0
	current.set_shader_parameter("elapsed",elapsed)
	for update in grid:
		update.call(on)

func install(s):
	var source = s.kit.GUIDE.instantiate()
	profile = source.get_node("Slide_glow").mesh
	for lamp in keys:
		var beam := MeshInstance3D.new()
		beam.mesh = profile
		beam.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		beam.custom_aabb = AABB(Vector3(-10,-10,-10),Vector3.ONE*20)
		var mat := ShaderMaterial.new()
		mat.shader = preload("res://crosslight.gdshader")
		mat.set_shader_parameter("direction",-lamp.basis.z)
		beam.material_override = mat
		lamp.add_child(beam)
		grid.append(func(_on: bool): mat.set_shader_parameter("hue",lamp.light_color))
	source.free()
	install_dynamo(s)
	for x in [-1.75,1.75]:
		var pos := Vector3(x,1.62,21.37)
		var beacon: MeshInstance3D = s.kit.mount(s,s.kit.GUIDE,pos,LIVE)
		beacon.rotation.y = PI
		var spill := OmniLight3D.new()
		spill.position = pos+Vector3.FORWARD*0.51
		spill.omni_range = 3.65
		s.add_child(spill)
		connect_grid(beacon,spill,LIVE,2.5)
	column(s,Vector3(22,6.22,0),Color("9df3bc"),true)
	column(s,Vector3(-22,6.22,0),Color("ffb268"),true)
	column(s,Vector3(0,6.22,-11),Color("9abaff"),true)
	column(s,Vector3(0,6.24,0),Color("80d4ff"),false)
	column(s,Vector3(0,6.26,19.1),LIVE,true)
	column(s,Vector3(-22,6.8,-18.6),Color("ac95ff"),true)
	# A low, local sun keeps the sealed rooms out of the outdoor light.
	for x in [0.0,20.0]:
		var sun := SpotLight3D.new()
		s.add_child(sun)
		sun.position = Vector3(x-4.8,4.2,38)
		sun.look_at(Vector3(x,0,26))
		sun.light_color = Color("ffa25e")
		sun.light_energy = 6.0
		sun.spot_range = 21
		sun.spot_attenuation = 0.42
		sun.spot_angle = 39
		sun.shadow_enabled = true

func column(s, pos: Vector3, tint: Color, switched: bool):
	var light := SpotLight3D.new()
	light.position = pos
	light.rotation.x = -PI/2
	light.spot_range = pos.y+2.5
	light.spot_angle = 32
	light.spot_attenuation = 0.55
	s.add_child(light)
	var beam := MeshInstance3D.new()
	beam.mesh = profile
	beam.position = pos
	beam.custom_aabb = AABB(Vector3(-3,-pos.y,-3),Vector3(6,pos.y,6))
	beam.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var mat := ShaderMaterial.new()
	mat.shader = preload("res://scatter.gdshader")
	mat.set_shader_parameter("height",pos.y)
	beam.material_override = mat
	s.add_child(beam)
	var update := func(on: bool):
		var hue := tint if on else EMERGENCY
		light.light_color = hue
		light.light_energy = 7.5 if on else 3.5
		mat.set_shader_parameter("tint",hue)
	if switched:
		grid.append(update)
	else:
		update.call(true)

var rotor: Node3D
var copper: Node3D
var flux: Node3D
var core := StandardMaterial3D.new()
var charge := 0.0
var motes: Array[MultiMeshInstance3D] = []

func install_dynamo(s):
	var assembly := preload("res://art/dynamo.glb").instantiate()
	s.add_child(assembly)
	assembly.position = Vector3(0,5.03,20.94)
	rotor = assembly.get_node("Rotor")
	copper = assembly.get_node("Copper")
	flux = assembly.get_node("Flux")
	core.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	core.emission_enabled = true
	flux.material_override = core
	for node in assembly.get_children():
		node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	advance(0)
	# Localised pools under fixtures, away from the deck and spawn vents.
	for center in [Vector3(0,1.35,0),Vector3(0,1.35,17.7),Vector3(-22,1.35,-18.6),
			Vector3(22,1.35,0),Vector3(-22,1.35,0),Vector3(0,1.35,-11)]:
		add_motes(s,center)

func add_motes(s, center: Vector3):
	var batch := MultiMesh.new()
	batch.transform_format = MultiMesh.TRANSFORM_3D
	batch.mesh = profile
	batch.instance_count = 96
	var cloud := MultiMeshInstance3D.new()
	cloud.multimesh = batch
	cloud.position = center
	cloud.custom_aabb = AABB(Vector3(-3,-0.2,-3),Vector3(6,5.1,6))
	cloud.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	cloud.visibility_range_end = 27
	var finish := ShaderMaterial.new()
	finish.shader = preload("res://motes.gdshader")
	cloud.material_override = finish
	for i in batch.instance_count:
		var r := sqrt((i+0.5)/batch.instance_count)*2.45
		var offset := Vector3(r*cos(2.4*i),0,r*sin(2.4*i))
		batch.set_instance_transform(i,Transform3D(Basis.IDENTITY,offset))
	s.add_child(cloud)
	motes.append(cloud)
	var hue := Color("b4deff") if center.z<10 else LIVE
	if center.x==0 and center.z==0:
		finish.set_shader_parameter("tint",hue)
	else:
		grid.append(func(on: bool): finish.set_shader_parameter("tint",hue if on else EMERGENCY))

func advance(dt: float):
	if active==1:
		elapsed += dt
		current.set_shader_parameter("elapsed",elapsed)
	var target := 1.0 if active==1 else 0.0
	charge = move_toward(charge,target,dt*(0.72 if target>0 else 1.1))
	var speed := smoothstep(0.0,1.0,charge)
	rotor.rotate_z(dt*speed*1.28)
	copper.rotate_z(-dt*speed*0.42)
	flux.rotate_z(dt*speed*0.68)
	core.albedo_color = Color("b95018").lerp(LIVE,speed)
	core.emission = core.albedo_color
	core.emission_energy_multiplier = 0.22+speed*(2.4+0.38*sin(rotor.rotation.z*6.0))

# Replace one pair of ceiling floods in each pilot room with crossed keys.
# The rear Watch Floor bank stays cool even on the emergency circuit.
const BROW = preload("res://art/armory/eyebrow.glb")
var keys: Array[SpotLight3D] = []
var washes: Array[SpotLight3D] = []

func key(s, fixture: MeshInstance3D, pos: Vector3, hall: bool):
	var light := SpotLight3D.new()
	s.add_child(light)
	light.position = pos-Vector3.UP*0.32
	light.look_at(Vector3(-signf(pos.x)*0.9,0.95,14.3 if hall else -1.15))
	light.spot_angle = 36
	light.spot_angle_attenuation = 1.55
	light.spot_range = 12.8 if hall else 11.4
	light.spot_attenuation = 0.51
	light.shadow_enabled = true
	light.shadow_bias = 0.055
	light.shadow_normal_bias = 0.55
	light.distance_fade_enabled = true
	light.distance_fade_begin = 22
	light.distance_fade_shadow = 18
	light.distance_fade_length = 5
	keys.append(light)
	var finish: ShaderMaterial = fixture.material_override.duplicate()
	fixture.material_override = finish
	var update := func(on: bool):
		var tint := LIVE if hall else Color("9ad9ff")
		if pos.x>0:
			tint = Color("ffce91") if hall else Color("d6ebff")
		if not on:
			tint = Color("ff883e") if hall or pos.x>0 else Color("83beef")
		light.light_color = tint
		light.light_energy = (9.2 if pos.x<0 else 5.0) if on else (6.3 if pos.x<0 else 3.4)
		finish.set_shader_parameter("light_color",tint)
	grid.append(update)

# Center of the light pool, primary color and opposing fill by station sector.
const WINGS = {
	1: [Vector3(0,1,-14.3), Color("83baff"), Color("c9e8ff")],
	2: [Vector3(22,1,0), Color("6ef5c6"), Color("c8eaff")],
	3: [Vector3(-20.5,1,0), Color("ffb567"), Color("bfd6ff")],
	5: [Vector3(-22,1,-17.5), Color("b197ff"), Color("72ebff")],
	6: [Vector3(22,1,14), Color("ffc48b"), Color("ffe6bd")],
	7: [Vector3(0,1,28), Color("6edaff"), Color("c1d4ff")]
}
const GALLERY = preload("res://art/armory/gallery.glb")

func wing_key(s, fixture: MeshInstance3D, pos: Vector3, room: int) -> bool:
	if not WINGS.has(room) or pos.y>7.0:
		return false
	var center: Vector3 = WINGS[room][0]
	# Put the source at the far end of the approach to each landmark.
	var along_x := room in [2,3,6,7]
	var offset := pos-center
	var bank := offset.x if along_x else offset.z
	if (bank>0) != (room!=3):
		return false
	var across := offset.z if along_x else offset.x
	var target := center-(Vector3.BACK if along_x else Vector3.RIGHT)*signf(across)*0.8
	var light := SpotLight3D.new()
	s.add_child(light)
	light.position = pos-Vector3.UP*0.32
	light.look_at(target)
	light.spot_angle = 39
	light.spot_angle_attenuation = 1.45
	light.spot_range = 12.2
	light.spot_attenuation = 0.53
	light.light_specular = 0.52
	# Only the stronger lamp pays for a shadow map in each wing.
	light.shadow_enabled = across<0
	light.shadow_bias = 0.055
	light.shadow_normal_bias = 0.55
	light.distance_fade_enabled = true
	light.distance_fade_begin = 17
	light.distance_fade_shadow = 14
	light.distance_fade_length = 4
	keys.append(light)
	var finish: ShaderMaterial = fixture.material_override.duplicate()
	fixture.material_override = finish
	var update := func(on: bool):
		var tint: Color = WINGS[room][1 if across<0 else 2]
		if not on:
			tint = tint.lerp(EMERGENCY,0.22) if across<0 else Color("ff9950")
		light.light_color = tint
		light.light_energy = (9.0 if across<0 else 4.6)*(1.0 if on else 0.68)
		finish.set_shader_parameter("light_color",tint)
	grid.append(update)
	return true

func under_gallery(s, pos: Vector3):
	var fixture: MeshInstance3D = s.kit.mount(s,GALLERY,Vector3(pos.x,3.757,-16.62),Color("91cbff"))
	var spill := OmniLight3D.new()
	s.add_child(spill)
	spill.position = fixture.position+Vector3(0,-0.42,0.38)
	spill.omni_range = 5.2
	connect_grid(fixture,spill,Color("91cbff"),2.45)

func wash(s, root: Node3D, room: int):
	var hall := room==4
	var at := Vector3(0,2.63,0.23)
	var fixture: MeshInstance3D = s.kit.mount(root,BROW,at,LIVE)
	var finish: ShaderMaterial = fixture.material_override.duplicate()
	fixture.material_override = finish
	var light := SpotLight3D.new()
	root.add_child(light)
	light.position = at+Vector3(0,-0.10,0.46)
	light.rotation.x = -1.84
	light.spot_range = 5.2
	light.spot_angle = 46
	light.spot_angle_attenuation = 1.25
	light.spot_attenuation = 0.65
	light.distance_fade_enabled = true
	light.distance_fade_begin = 16
	light.distance_fade_length = 5
	washes.append(light)
	var update := func(on: bool):
		var tint := LIVE if hall else Color("79cfff")
		if not on:
			tint = Color("ffc080") if hall else Color("93c3ed")
		if WINGS.has(room):
			tint = WINGS[room][1] if on else Color("ffd19d")
		light.light_color = tint
		light.light_energy = 6.2 if on else 3.7
		finish.set_shader_parameter("light_color",tint)
	grid.append(update)

var shade: ShaderMaterial

func contact(actor: Node3D) -> MeshInstance3D:
	if not shade:
		shade = ShaderMaterial.new()
		shade.shader = preload("res://contact.gdshader")
	var pad := MeshInstance3D.new()
	pad.mesh = profile
	pad.material_override = shade
	pad.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	pad.custom_aabb = AABB(Vector3(-1,-0.1,-1),Vector3(2,0.2,2))
	pad.visible = false
	actor.add_child(pad)
	return pad
