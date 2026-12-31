extends RefCounted

const EMERGENCY := Color("ff8137")
const LIVE := Color("61f9e4")
var active := -1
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
	for update in grid:
		update.call(on)

func install(s):
	var source = s.kit.GUIDE.instantiate()
	profile = source.get_node("Slide_glow").mesh
	source.free()
	for x in [-1.75,1.75]:
		var pos := Vector3(x,1.62,21.37)
		var beacon: MeshInstance3D = s.kit.mount(s,s.kit.GUIDE,pos,LIVE)
		beacon.rotation.y = PI
		var spill := OmniLight3D.new()
		spill.position = pos+Vector3.FORWARD*0.51
		spill.omni_range = 3.65
		s.add_child(spill)
		connect_grid(beacon,spill,LIVE,2.5)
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
