extends NavigationRegion3D

# Relay Nine. Coordinates are in metres, +Z points toward the loading doors.
const STARTS = [Vector3(-5,0.1,3), Vector3(-3,0.1,3), Vector3(-5,0.1,4.6), Vector3(-3,0.1,4.6)]
const VENTS = [Vector3(-7,0.1,-5), Vector3(7,0.1,-5), Vector3(-8,0.1,4.8),
	Vector3(8,0.1,4.8), Vector3(-5,4.1,-5), Vector3(5,4.1,-5)]
const CONCRETE = Color("777570")
const STEEL = Color("374249")
const BLACK = Color("171f22")
const AMBER = Color("eb7830")
const ICE = Color("83d7e5")
var materials := {}

func block(pos: Vector3, size: Vector3, color: Color, solid := true, slope := 0.0, glow := false):
	var mesh := MeshInstance3D.new()
	var cube := BoxMesh.new()
	cube.size = size
	mesh.mesh = cube
	var key := color.to_html() + str(glow)
	if not materials.has(key):
		var mat := StandardMaterial3D.new()
		mat.albedo_color = color
		mat.metallic = 0.4 if color == STEEL else 0.08
		mat.roughness = 0.8
		if glow:
			mat.emission_enabled = true
			mat.emission = color
			mat.emission_energy_multiplier = 2.0
		elif color == CONCRETE or color == STEEL:
			mat.albedo_texture = preload("res://art/cast.webp")
			mat.uv1_triplanar = true
			mat.uv1_world_triplanar = true
			mat.uv1_scale = Vector3.ONE * 0.25
		materials[key] = mat
	mesh.material_override = materials[key]
	mesh.position = pos
	mesh.rotation.x = slope
	add_child(mesh)
	if solid:
		var body := StaticBody3D.new()
		var shape := CollisionShape3D.new()
		shape.shape = BoxShape3D.new()
		shape.shape.size = size
		body.add_child(shape)
		mesh.add_child(body)

func sign_at(title: String, pos: Vector3, color: Color, angle := 0.0):
	var label := Label3D.new()
	label.text = title
	label.position = pos
	label.rotation.y = angle
	label.font_size = 84
	label.pixel_size = 0.0045
	label.modulate = color
	label.outline_size = 10
	add_child(label)
	return label

func lamp(pos: Vector3, color: Color):
	block(pos, Vector3(2.6,0.13,0.45), BLACK, false)
	block(pos-Vector3.UP*0.08, Vector3(2.35,0.05,0.29), color, false, 0, true)
	var light := OmniLight3D.new()
	light.position = pos - Vector3.UP * 0.55
	light.light_color = color
	light.light_energy = 3.3
	light.omni_range = 9
	light.shadow_enabled = true
	add_child(light)

func _ready():
	var sky := WorldEnvironment.new()
	var env := Environment.new()
	env.background_mode = Environment.BG_COLOR
	env.background_color = Color("1e272e")
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color("abb9cb")
	env.ambient_light_energy = 0.42
	env.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	env.glow_enabled = true
	sky.environment = env
	add_child(sky)
	block(Vector3(0,-0.15,0), Vector3(24,0.3,12), CONCRETE)
	block(Vector3(0,8.1,0), Vector3(24,0.2,12), BLACK)
	block(Vector3(0,3.88,-3), Vector3(18,0.24,6), STEEL)
	block(Vector3(0,4.54,-0.08), Vector3(18,1.08,0.16), STEEL)
	block(Vector3(0,5.08,-0.08), Vector3(18,0.07,0.2), AMBER, false)
	sign_at("03   /   RELAY NINE",Vector3(0,4.53,0.02),Color.WHITE)
	sign_at("03   CONTROL",Vector3(0,6,-5.84),ICE)
	for side in [-1,1]:
		var x: float = side * 10.5
		var tint := ICE if side < 0 else AMBER
		block(Vector3(12*side,4,0), Vector3(0.24,8,12), CONCRETE)
		block(Vector3(0,4,6*side), Vector3(24,8,0.24), CONCRETE)
		block(Vector3(9*side,2.7,0), Vector3(0.2,5.4,6.3), STEEL)
		block(Vector3(9*side,2,-4.55), Vector3(0.2,4,3), CONCRETE)
		block(Vector3(x,3.88,-4.5), Vector3(3,0.24,3), STEEL)
		# A continuous collider under the treads avoids head bob and snagging.
		block(Vector3(x,1.968,-0.06), Vector3(3,0.2,sqrt(52.0)), STEEL, true, atan2(4.0,6.0))
		for i in 24:
			block(Vector3(x,(i+0.5)/6.0,3-(i+0.5)/4.0), Vector3(2.94,0.155,0.25), BLACK, false)
			block(Vector3(x,(i+1)/6.0,3-i/4.0),Vector3(2.93,0.02,0.035),tint,false)
		lamp(Vector3(x,6.8,-1),tint)
		lamp(Vector3(4*side,3.55,-2),tint)
		lamp(Vector3(5*side,6.1,3.5),tint)
		lamp(Vector3(4*side,7.7,-3),Color("d1e8ff"))
		# Two utility rooms with a wide entrance each.
		block(Vector3(5*side,1.88,-4),Vector3(0.2,3.76,4),CONCRETE)
		for edge in [-1,1]:
			block(Vector3(7*side+edge*1.53,1.88,-2), Vector3(0.94,3.76,0.2),CONCRETE)
		block(Vector3(7*side,3.23,-2),Vector3(2.2,1.06,0.2),STEEL)
		sign_at("04   STORES" if side < 0 else "05   MED BAY",Vector3(7*side,3.2,-1.88),tint)
		lamp(Vector3(7*side,3.47,-4),Color("f8d8b0"))
		sign_at("01   DISPATCH" if side < 0 else "02   TURBINE",Vector3(2.6*side,3.04,-5.84),tint)
		# Cover islands and overhead pipe runs.
		var center := Vector3(4.8*side,0.68,1)
		block(center,Vector3(2.3,1.36,1.8),STEEL)
		for y in [0.19,1.18]:
			block(Vector3(center.x,y,1),Vector3(2.35,0.09,1.85),BLACK,false)
		for k in [-1,1]:
			block(center+Vector3(k*0.85,0,0),Vector3(0.08,1.37,1.84),tint,false)
			block(Vector3(side*5+k*0.2,7.74,0),Vector3(0.21,0.24,12),STEEL,false)
		for z in [3.35,5.47]:
			block(Vector3(side*7,0.007,z),Vector3(9.5,0.012,0.06),tint,false)
		for z in [-4,0,4]:
			block(Vector3(side*11.82,4,z),Vector3(0.14,8,0.22),BLACK,false)
		for k in 4:
			block(Vector3(side*(2+k*0.8),4.93,-5.56),Vector3(0.76,1.86,0.5),BLACK,false)
			for row in 5:
				block(Vector3(side*(2+k*0.8),4.4+row*0.3,-5.3),Vector3(0.48,0.04,0.03),tint,false,0,true)
	# Split the ground floor but leave two crossovers.
	block(Vector3(0,1.88,0),Vector3(0.25,3.76,5.2),CONCRETE)
	for point in VENTS:
		var wall_z := -5.84 if point.z < 0 else 5.84
		var vent := Vector3(point.x,point.y+1.05,wall_z)
		block(vent,Vector3(1.8,2.3,0.06),BLACK,false)
		for i in 6:
			block(vent+Vector3(0,i*0.36-0.91,-signf(wall_z)*0.04),Vector3(1.65,0.05,0.03),Color("ce321c"),false,0,true)
	install_shops()
	if not multiplayer.is_server():
		return
	var nav := NavigationMesh.new()
	nav.geometry_parsed_geometry_type = NavigationMesh.PARSED_GEOMETRY_STATIC_COLLIDERS
	nav.cell_size = 0.125
	nav.cell_height = 0.1
	nav.agent_height = 1.8
	nav.agent_radius = 0.375
	nav.agent_max_climb = 0.3
	nav.agent_max_slope = 42
	navigation_mesh = nav
	NavigationServer3D.map_set_cell_size(get_world_3d().navigation_map,nav.cell_size)
	NavigationServer3D.map_set_cell_height(get_world_3d().navigation_map,nav.cell_height)
	bake_navigation_mesh(false)

const STATIONS = [Vector3(-2.6,0,-5.66), Vector3(2.6,0,-5.66), Vector3(0,4,-5.45)]

func install_shops():
	for i in 3:
		var p: Vector3 = STATIONS[i]
		var color := [ICE,AMBER,Color("b881ff")][i] as Color
		var title: String = ["VESPER 31   /   650","KILN 8   /   800","NIGHT SHIFT   /   950"][i]
		if i == 2:
			block(p+Vector3.UP*1.17,Vector3(2,2.34,0.77),STEEL,true)
			p.z += 0.39
			var panel := Sprite3D.new()
			panel.texture = preload("res://art/night.webp")
			panel.pixel_size = 2.34 / panel.texture.get_height()
			panel.position = p+Vector3(0,1.17,0.09)
			add_child(panel)
			sign_at("950 PTS",p+Vector3(0,2.56,0.12),color).pixel_size = 0.0024
			continue
		block(p+Vector3.UP*1.46,Vector3(1.78,1.03,0.12),BLACK,false)
		for y in [1.0,1.94]:
			block(p+Vector3(0,y,0.08),Vector3(1.66,0.025,0.02),color,false,0,true)
		block(p+Vector3(0,1.55,0.1),Vector3(1.34,0.12,0.08),color,false,0,true)
		block(p+Vector3(-0.41,1.42,0.1),Vector3(0.15,0.31,0.08),color,false,0,true)
		block(p+Vector3(0.15,1.41,0.1),Vector3(0.34 if i==1 else 0.13,0.18,0.08),color,false,0,true)
		sign_at(title,p+Vector3(0,2.17,0.12),color).pixel_size = 0.0018
