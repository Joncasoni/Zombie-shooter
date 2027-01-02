extends NavigationRegion3D

# Relay Nine. Coordinates are in metres, +Z points toward the loading doors.
const STARTS = [Vector3(-2,0.1,3),Vector3(2,0.1,3),Vector3(-2,0.1,4.6),Vector3(2,0.1,4.6)]
const VENTS = [
	Vector3(-8,0.1,-5),Vector3(8,0.1,-5),Vector3(-8,0.1,5),Vector3(8,0.1,5),
	Vector3(-6,4.1,-21),Vector3(6,4.1,-21),
	Vector3(17,0.1,-7),Vector3(27,0.1,7),
	Vector3(-17,0.1,7),Vector3(-27,0.1,-7),
	Vector3(-9.6,0.1,21),Vector3(7,0.1,21),
	Vector3(-29,0.1,-23),Vector3(-15,0.1,-23)]
const ZONES = ["WATCH FLOOR","LONG RANGE","RADAR OPS","GARRISON","POWER HALL","AEGIS FOUNDRY","WORKSHOP","SUIT BAY","SUNRISE DECK"]
const GATES = [Vector3(0,0,-6),Vector3(12,0,0),Vector3(-12,0,0),Vector3(0,0,6),Vector3(-22,0,-8),Vector3(22,0,8),Vector3(-5,0,22)]
const ANGLES = [0.0,-PI/2,PI/2,PI,0.0,PI,PI]
const STATIONS = [Vector3(-4.15,0,-5.51),Vector3(22,0,-7.64),Vector3(0,4,-21.42)]
const SHIELD_STATION := Vector3(-22,0,-21.4)
const SHIELD_PRICE := 1000
var shield_sign: Label3D
var emitter: Node3D
var emitter_light: OmniLight3D
const LIME = Color("7cfcaa")
var opened := 0
var gates := []
var shutters := []
var alarms := []
var lights := []
var blades := []
var vent_roots := []
var slides: Array[Node3D] = []
var clearance: Array[float] = []
var scopes := []

static func sector(pos: Vector3) -> int:
	if pos.z>=22 and pos.x<8: return 7
	if pos.z>=20 and pos.x>=8 and (pos.z>=22 or pos.x>=12): return 8
	if pos.x>=12 and pos.z>=8: return 6
	if pos.x< -12 and pos.z< -8: return 5
	if pos.z < -6 and absf(pos.x)<12: return 1
	if pos.x>12: return 2
	if pos.x< -12: return 3
	if pos.z>6: return 4
	return 0

func door_price() -> int:
	var price := 750
	for i in GATES.size():
		if opened & (1<<i):
			price += 250
	return price

func can_unlock(i: int) -> bool:
	var required: int = [0,0,0,0,4,2,8][i]
	return not (opened & (1<<i)) and (opened & required)==required

const BENCH := Vector3(30.95,0,14)
const LOCKERS := [Vector3(26,0,19.28),Vector3(7.25,0,25)]
const EXITS := [Vector3(22,0,20),Vector3(8,0,28)]

func at_bench(pos: Vector3) -> bool:
	return accessible(pos) and pos.distance_to(BENCH)<2.65

func at_locker(pos: Vector3) -> bool:
	return accessible(pos) and ((sector(pos)==6 and pos.distance_to(LOCKERS[0])<2.35) or (sector(pos)==7 and pos.distance_to(LOCKERS[1])<2.35))

func at_airlock(pos: Vector3) -> bool:
	return pos.distance_to(EXITS[0])<2.85 or pos.distance_to(EXITS[1])<2.85

# Route across the one open entrance until the squad completes the loop.
func path_target(origin: Vector3, target: Vector3) -> Vector3:
	var route := opened & 96
	var outside := sector(origin)>=6
	if route in [32,64] and outside!=(sector(target)>=6):
		return GATES[5 if route==32 else 6]+Vector3(0,0,-0.85 if outside else 0.85)
	return target

var specimen := MeshInstance3D.new()
var shown_gun := -1

func show_bench(gun: int):
	if gun>=0 and gun!=shown_gun:
		shown_gun = gun
		outfitter.fit(specimen,gun,Vector3(0,1.48,0.16),1.65,0.57)

func at_shields(pos: Vector3) -> bool:
	return accessible(SHIELD_STATION) and pos.distance_to(SHIELD_STATION)<2.25

func accessible(pos: Vector3) -> bool:
	var zone := sector(pos)
	if zone>=6: return bool(opened & 96)
	return zone==0 or bool(opened & (1<<(zone-1)))

const CONCRETE = Color("435461")
const DECK = Color("acb8be")
const STEEL = Color("89949c")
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
		elif color == CONCRETE or color == STEEL or color == DECK:
			mat.albedo_texture = preload("res://art/hull.webp") if color==CONCRETE else preload("res://art/deck.webp")
			mat.metallic = 0.18
			# Break up repeating panels with a second, world-aligned wear pattern.
			mat.roughness_texture = preload("res://art/cast.webp")
			mat.roughness_texture_channel = BaseMaterial3D.TEXTURE_CHANNEL_RED
			mat.roughness = 0.55 if color==DECK else 0.97
			mat.detail_enabled = true
			mat.detail_uv_layer = BaseMaterial3D.DETAIL_UV_2
			mat.detail_blend_mode = BaseMaterial3D.BLEND_MODE_MUL
			mat.detail_albedo = mat.roughness_texture
			mat.detail_mask = mat.roughness_texture
			mat.uv2_triplanar = true
			mat.uv2_world_triplanar = true
			mat.uv2_scale = Vector3(0.31,0.17,0.31)
			var bump := mat.albedo_texture.get_image()
			if bump.is_compressed():
				bump.decompress()
			bump.bump_map_to_normal_map(1.9 if color==DECK else 1.2)
			bump.generate_mipmaps()
			mat.normal_enabled = true
			mat.normal_texture = ImageTexture.create_from_image(bump)
			mat.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS_ANISOTROPIC
			mat.uv1_triplanar = true
			mat.uv1_world_triplanar = true
			mat.uv1_scale = Vector3.ONE * (0.5 if color==DECK else 0.25)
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

	return mesh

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

var kit := preload("res://station_kit.gd").new()
var lighting := preload("res://illumination.gd").new()
var exterior := preload("res://skyline.gd").new()

func lamp(pos: Vector3, color: Color):
	var room := sector(pos)
	if room==1 and pos.y<4:
		lighting.under_gallery(self,pos)
		return
	var fixture := kit.mount(self,kit.FIXTURE,pos,color)
	if (room==0 and pos.z<0) or (room==4 and pos.z>14):
		lighting.key(self,fixture,pos,room==4)
		return
	if lighting.wing_key(self,fixture,pos,room):
		return
	var light := OmniLight3D.new()
	light.position = pos - Vector3.UP * 0.55
	light.light_color = color
	light.light_energy = 1.45 if room==0 else 2.05
	light.omni_range = 9
	add_child(light)
	if sector(pos) in [1,4,5]:
		lighting.connect_grid(fixture,light,color,1.85 if room==4 else 2.15)

func _ready():
	var sky := WorldEnvironment.new()
	var env := Environment.new()
	env.background_mode = Environment.BG_COLOR
	env.background_color = Color("1e272e")
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color("abb9cb")
	env.ambient_light_energy = 0.39
	env.fog_enabled = true
	env.fog_density = 0.009
	env.fog_light_color = Color("446684")
	env.fog_light_energy = 0.54
	if RenderingServer.get_current_rendering_method() == "forward_plus":
		env.ssao_enabled = true
		env.ssao_radius = 1.15
		env.ssao_intensity = 1.9
	env.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	env.glow_enabled = true
	exterior.build(self,env)
	sky.environment = env
	add_child(sky)
	# Use one shared pair of finishes on all four Power Hall conduits.
	var bands := StandardMaterial3D.new()
	bands.albedo_color = Color("8d4823")
	bands.emission_enabled = true
	bands.emission = AMBER
	lighting.grid.append(func(on: bool): bands.emission_energy_multiplier = 0.46 if on else 0.18)
	# A full watch floor surrounded by four independently pressurized wings.
	for i in 5:
		var center: Vector3 = [Vector3.ZERO,Vector3(0,0,-14),Vector3(22,0,0),Vector3(-22,0,0),Vector3(0,0,14)][i]
		var w := 20.0 if i in [2,3] else 24.0
		var d := 12.0 if i==0 else 16.0
		var tint: Color = [ICE,Color("9faaff"),LIME,Color("edbe88"),AMBER][i]
		block(center+Vector3.DOWN*0.15,Vector3(w,0.3,d),DECK)
		block(center+Vector3.UP*8.1,Vector3(w,0.2,d),BLACK)
		for side in [-1,1]:
			for z in [-1,1]:
				lamp(center+Vector3(side*w*0.235,6.85,z*d*0.248),tint if z==1 else Color("e3edff"))
			block(center+Vector3(side*2.2,0.005,0),Vector3(0.055,0.008,d-0.7),tint,false)
			for offset in [0,0.41]:
				block(center+Vector3(side*(w*0.39+offset),7.55,0),Vector3(0.32,0.34,d),STEEL,false)
		for z in [-1,0,1]:
			block(center+Vector3(0,7.34,z*d*0.39),Vector3(w,0.52,0.4),STEEL,false)
			block(center+Vector3(0,7.07,z*d*0.39),Vector3(w*0.68,0.04,0.09),tint,false,0,true)
	# Double-sided, recessed portal walls.
	for i in GATES.size():
		var portal := Node3D.new()
		add_child(portal)
		portal.position = GATES[i]
		portal.rotation.y = ANGLES[i]
		trim_portal(portal,i)
		if i in [1,2,4,5]:
			var hue: Color = [ICE,LIME,AMBER,ICE,ICE,AMBER][i]
			kit.mount(portal,kit.TRANSOM,Vector3(0,5.67,0.325),hue)
			var numeral = sign_at("0%d"%(i+1),Vector3(0,5.67,0.74),hue)
			numeral.pixel_size = 0.014
			numeral.outline_size = 0
			numeral.reparent(portal,false)
		var extent := 10.0 if i in [4,5] else (8.0 if i in [1,2] else 12.0)
		for side in [-1,1]:
			if i==6: extent = 3.0 if side>0 else 13.0
			var height := 4.14 if i in [0,3] else 8.0
			var wall = block(Vector3(side*(extent+2)*0.5,height/2,0),Vector3(extent-2,height,0.64),CONCRETE)
			if height<8:
				box_in(portal,Vector3(side*9.9,6.07,0),Vector3(4.2,3.86,0.64),CONCRETE)
			wall.reparent(portal,false)
			for face in [-1,1]:
				box_in(portal,Vector3(side*2.08,1.86,face*0.37),Vector3(0.25,3.72,0.25),STEEL)
				box_in(portal,Vector3(side*2.08,1.86,face*0.51),Vector3(0.056,3.39,0.05),ICE,true)
				box_in(portal,Vector3(side*(extent-0.5),3.8,face*0.33),Vector3(0.36,7.6,0.3),STEEL)
		var low := i in [0,3]
		if low:
			box_in(portal,Vector3(0,7.79,0),Vector3(15.6,0.42,0.64),STEEL)
		var lintel = block(Vector3(0,3.9 if low else 5.83,0),Vector3(4,0.48 if low else 4.34,0.64),STEEL)
		lintel.reparent(portal,false)
		var back = sign_at({4:"03   GARRISON",5:"02   RADAR OPS",6:"04   POWER HALL"}.get(i,"00   WATCH FLOOR"),Vector3(0,4.04,-0.36),ICE,PI)
		back.reparent(portal,false)
		back.pixel_size = 0.003
	for side in [-1,1]:
		viewport_wall(Vector3(side*32,0,0),-side*PI/2,16,14,4.12,5.6)
		if side<0: block(Vector3(0,4,-22),Vector3(24,8,0.32),CONCRETE)
		block(Vector3(side*10,4,22),Vector3(4,8,0.32),CONCRETE)
		for z in [-1,1]:
			if side!=z:
				block(Vector3(side*22,4,z*8),Vector3(20,8,0.32),CONCRETE)
			block(Vector3(side*12,4,z*15),Vector3(0.32,8,14),CONCRETE)
		for s in [-1,1]:
			cargo(Vector3(side*5.5,0,s*2.55),ICE)
			cargo(Vector3(side*5,0,14+s*4.5),AMBER)
		# Communications gallery with ramps under the treads.
		var x: float = side*10.5
		block(Vector3(x,3.88,-18.5),Vector3(3,0.24,7),STEEL)
		block(Vector3(x,1.968,-12.06),Vector3(3,0.2,sqrt(52.0)),STEEL,true,atan2(4.0,6.0))
		block(Vector3(9*side,2.57,-12),Vector3(0.19,5.14,6.28),STEEL)
		block(Vector3(9*side,1.88,-18.5),Vector3(0.19,3.76,7),STEEL)
		for k in 24:
			block(Vector3(x,(k+0.5)/6.0,-9-(k+0.5)/4.0),Vector3(2.93,0.155,0.25),BLACK,false)
			block(Vector3(x,(k+1)/6.0,-9-k/4.0),Vector3(2.93,0.02,0.035),ICE,false)
		lamp(Vector3(x,7.5,-14),ICE)
		lamp(Vector3(side*4.5,3.53,-19),ICE)
		for k in 4:
			var rack := Vector3(side*(2.5+k*0.98),0,-19)
			block(rack+Vector3.UP*1.48,Vector3(0.94,2.96,1.5),STEEL)
			for n in 7:
				block(rack+Vector3(0,0.37+n*0.35,0.77),Vector3(0.69,0.034,0.05),ICE,false,0,true)
		# Armored power conduits and stacked bunks.
		for xoff in [-1,1]:
			var base := Vector3(side*6.5,0,14+xoff*1.64)
			block(base+Vector3.UP*4,Vector3(2,8,2),STEEL)
			for j in 6:
				block(base+Vector3.UP*(0.85+j*1.1),Vector3(2.08,0.13,2.08),AMBER,false,0,true).material_override = bands
			var bunk := Vector3(-22+xoff*4,0,side*4)
			block(bunk+Vector3.UP*1.4,Vector3(4,2.8,1.7),STEEL)
			for j in 2:
				block(bunk+Vector3(0,0.8+j*1.25,-side*0.86),Vector3(3.55,0.97,0.04),BLACK,false)
				block(bunk+Vector3(0,0.47+j*1.25,-side*0.92),Vector3(3.36,0.19,0.2),CONCRETE,false)
				block(bunk+Vector3(0,1.19+j*1.25,-side*0.9),Vector3(2.8,0.035,0.04),AMBER,false,0,true)
		cargo(Vector3(22+side*4,0,side*3.9),LIME)
		cargo(Vector3(-22,0,side*1.8),AMBER)
	block(Vector3(0,3.88,-19),Vector3(18,0.24,6),DECK)
	block(Vector3(0,4.56,-16),Vector3(18,1.12,0.17),STEEL)
	block(Vector3(0,5.14,-16),Vector3(18,0.06,0.19),ICE,false,0,true)
	sign_at("NIGHT SHIFT   /   UPPER LINK",Vector3(0,4.55,-15.89),Color.WHITE)
	sign_at("RELAY   09    //    ORBITAL WATCH",Vector3(0,7.46,-21.78),ICE).pixel_size = 0.0031
	window(Vector3(0,5.86,-5.65),0,15.6,3.45)
	window(Vector3(0,5.86,5.65),PI,15.6,3.45)
	window(Vector3(31.78,4.12,0),-PI/2,14,5.6)
	window(Vector3(-31.78,4.12,0),PI/2,14,5.6)
	scope(Vector3(4.3,0,-5.44),0,3.8)
	scope(Vector3(16.5,0,7.6),PI,4.6)
	block(Vector3(0,1.6,21.61),Vector3(3.5,3.2,0.14),BLACK,false)
	for x in [-4.3,4.3]:
		scope(Vector3(x,0,5.44),PI,3.6)
	cargo(Vector3(22,0,0),ICE)
	preload("res://watch.gd").new().build(self)
	build_foundry()
	kit.mount(self,kit.TRACKER,Vector3(0,6.72,0),ICE)
	preload("res://barracks.gd").new().build(self)
	preload("res://operations.gd").new().build(self)
	power_glow = preload("res://powerworks.gd").new().build(self)
	install_shops()
	block(BREAKER+Vector3.UP*1.22,Vector3(1.55,1.64,0.21),STEEL,false)
	for x in [-0.57,0.57]:
		block(BREAKER+Vector3(x,1.22,-0.13),Vector3(0.065,1.32,0.04),AMBER,false,0,true)
	# The plinth keeps the player clear of the moving handle.
	block(BREAKER+Vector3(0,0.31,-0.29),Vector3(1.57,0.62,0.69),STEEL)
	block(BREAKER+Vector3(0,0.55,-0.645),Vector3(1.48,0.038,0.028),AMBER,false)
	breaker.position = BREAKER
	add_child(breaker)
	grid_sign = sign_at("",BREAKER+Vector3(0,2.26,-0.21),AMBER,PI)
	grid_sign.pixel_size = 0.003
	shell.albedo_color = Color("986d86")
	shell.emission_enabled = true
	shell.emission = Color("51253c")
	shell.emission_energy_multiplier = 0.34
	shell.roughness = 0.24
	shell.albedo_texture = preload("res://art/chitin.webp")
	spore.albedo_color = Color("69ffcc")
	spore.emission_enabled = true
	spore.emission = Color("31cca4")
	for i in VENTS.size():
		fit_vent(i)
	viewport_wall(Vector3(32,0,14),-PI/2,12,10,4.5,3.5)
	window(Vector3(31.78,4.5,14),-PI/2,10,3.5)
	viewport_wall(Vector3(0,0,34),PI,16,13,3.7,5.2)
	window(Vector3(0,3.7,33.78),PI,13,5.2)
	preload("res://extension.gd").new().build(self)
	preload("res://landmarks.gd").new().build(self)
	# Assemble every bank before connecting the power circuit.
	lighting.install(self)
	set_power(false)
	var mount := Node3D.new()
	add_child(mount)
	mount.position = BENCH
	mount.rotation.y = -PI/2
	mount.add_child(specimen)
	sign_at("WEAPON MODS",BENCH+Vector3(-0.62,0.615,0),ICE,-PI/2).pixel_size = 0.0015
	build_nav()
	for i in EXITS.size():
		var barrier = block(EXITS[i]+Vector3.UP*2,Vector3(4,4,0.16) if i==0 else Vector3(0.16,4,4),ICE)
		barrier.visible = false
		barrier.get_child(0).collision_layer = 8
	for i in GATES.size():
		fit_gate(i)

func trim_portal(portal: Node3D, index: int):
	# The painted approach marks continue on the far side of each airlock.
	var hue: Color = [ICE,LIME,Color("edd688"),AMBER,Color("59eaff"),AMBER,ICE][index]
	for side in [-1.0,1.0]:
		if index==6 and side>0: continue
		for face in [-1.0,1.0]:
			box_in(portal,Vector3(4.02*side,0.225,0.351*face),Vector3(3.66,0.45,0.06),STEEL)
			box_in(portal,Vector3(4.02*side,0.393,0.39*face),Vector3(3.66,0.073,0.034),BLACK)
			for tick in 4:
				box_in(portal,Vector3((0.94+tick*0.24)*side,0.013,face*0.64),Vector3(0.12,0.009,0.35),AMBER).rotation.y = side*0.47
		var x := 6.14*float(side)
		box_in(portal,Vector3(x,1.95,0.355),Vector3(0.33,3.9,0.21),STEEL)
		box_in(portal,Vector3(x,2.25,0.474),Vector3(0.16,2.26,0.035),BLACK)
		box_in(portal,Vector3(x,2.78,0.5),Vector3(0.044,0.96,0.027),hue,true)
		box_in(portal,Vector3(4.11*side,3.57,0.43),Vector3(3.85,0.23,0.32),BLACK)
		box_in(portal,Vector3(4.11*side,3.44,0.558),Vector3(2.46,0.046,0.085),hue,true)
		if index in [0,3]:
			# A short pool of coloured light ties the displays to the deck.
			var spill := OmniLight3D.new()
			portal.add_child(spill)
			spill.position = Vector3(4.1*side,1.35,1.11)
			spill.light_color = hue
			spill.light_energy = 1.23
			spill.omni_range = 2.9
			box_in(portal,Vector3(9.87*side,2.02,0.359),Vector3(0.63,3.98,0.085),STEEL)
			box_in(portal,Vector3(8.01*side,3.59,0.42),Vector3(3.19,0.17,0.29),BLACK)
			var stencil = sign_at("R / 09",Vector3(8.02*side,2.99,0.359),Color("9db1b1"))
			stencil.pixel_size = 0.0049
			stencil.outline_size = 0
			stencil.reparent(portal,false)
		else:
			var marker = sign_at("0%d"%(index+1),Vector3(4.08*side,2.03,0.342),Color("25394c"))
			marker.pixel_size = 0.019
			marker.outline_size = 0
			marker.reparent(portal,false)

func cargo(pos: Vector3,tint: Color):
	block(pos+Vector3.UP*0.67,Vector3(2.42,1.34,1.64),STEEL).visible = false
	var case = preload("res://art/armory/cargo.glb").instantiate()
	add_child(case)
	case.position = pos
	for side in [-1,1]:
		sign_at("R9  /  CARGO",pos+Vector3(0,0.34,0.8*side),tint,PI if side<0 else 0.0).pixel_size = 0.00165

func viewport_wall(pos: Vector3,angle: float,span: float,w: float,y: float,h: float):
	var frame = block(pos+Vector3.UP*4,Vector3(span,8,0.32),CONCRETE)
	frame.rotation.y = angle
	frame.mesh = null
	for side in [-1,1]:
		box_in(frame,Vector3(side*(span+w)/4,0,0),Vector3((span-w)/2,8,0.32),CONCRETE)
		var height: float = (8-y if side>0 else y)-h/2
		box_in(frame,Vector3(0,side*(4-height/2),0),Vector3(w,height,0.32),CONCRETE)

func window(pos: Vector3,angle: float,w: float,h: float):
	var root := Node3D.new()
	add_child(root)
	root.position = pos
	root.rotation.y = angle
	var pane := MeshInstance3D.new()
	var glass := ShaderMaterial.new()
	glass.shader = preload("res://glass.gdshader")
	glass.set_shader_parameter("film",preload("res://art/armory/scuffs.webp"))
	lighting.grid.append(func(on: bool): glass.set_shader_parameter("live",on))
	var quad := QuadMesh.new()
	quad.size = Vector2(w,h)
	pane.mesh = quad
	pane.material_override = glass
	pane.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	root.add_child(pane)
	for s in [-1,1]:
		box_in(root,Vector3(0,h*0.5*s,0.06),Vector3(w+0.22,0.19,0.22),BLACK)
		box_in(root,Vector3(0,h*0.5*s,0.18),Vector3(w,0.035,0.02),ICE,true)
	for k in range(-2,3):
		box_in(root,Vector3(k*w/4,0,0.08),Vector3(0.155,h,0.22),STEEL)

func scope(pos: Vector3,angle: float,w: float):
	var root := Node3D.new()
	add_child(root)
	root.position = pos+Vector3.UP*1.75
	root.rotation.y = angle
	box_in(root,Vector3.ZERO,Vector3(w,2.58,0.14),STEEL)
	box_in(root,Vector3(0,0,0.08),Vector3(w-0.16,2.36,0.04),Color("071e27"))
	for k in 3:
		var circle := MeshInstance3D.new()
		var ring := TorusMesh.new()
		ring.outer_radius = 0.27+k*0.29
		ring.inner_radius = ring.outer_radius-0.013
		circle.mesh = ring
		circle.rotation.x = PI/2
		circle.position = Vector3(-0.49,0,0.12)
		root.add_child(circle)
		var ink := StandardMaterial3D.new()
		ink.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		ink.albedo_color = Color("228892")
		circle.material_override = ink
	var arm := Node3D.new()
	root.add_child(arm)
	arm.position = Vector3(-0.49,0,0.15)
	box_in(arm,Vector3(0.44,0,0),Vector3(0.88,0.018,0.015),LIME,true)
	scopes.append(arm)
	for k in 8:
		box_in(root,Vector3(-0.49+cos(k*4.7)*k*0.1,sin(k*3.4)*0.57,0.14),Vector3(0.052,0.052,0.02),AMBER if k==3 else ICE,true)
		box_in(root,Vector3(1,0.51-k*0.155,0.14),Vector3(0.41+0.23*sin(k),0.039,0.02),ICE,true)
	var legend = sign_at("RLY 09    /    TRACKING",Vector3(0,1,0.14),ICE)
	legend.pixel_size = 0.00165
	legend.reparent(root,false)

func build_nav():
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

var outfitter := preload("res://outfitter.gd").new()
var ammo_signs: Array[Label3D] = []
var displayed_price := -1

func show_price(price: int):
	if price==displayed_price:
		return
	displayed_price = price
	for label in ammo_signs:
		label.text = "AMMO   /   %d"%price

var wall_displays: Array[Node3D] = []

func arena_layout(enabled: bool):
	for item in wall_displays:
		item.visible = not enabled
	specimen.visible = not enabled
	vendor_sign.visible = not enabled
	outfitter.display.visible = not enabled
	outfitter.readout.visible = not enabled
	shield_sign.visible = not enabled
	if enabled:
		opened = (1<<gates.size())-1
		for i in gates.size():
			gates[i][2] = 1.2
			pose_gate(i,opened)
		set_power(true)

func install_shops():
	for i in 3:
		var p: Vector3 = STATIONS[i]
		var color := [ICE,AMBER,Color("b881ff")][i] as Color
		var title: String = "NIGHT SHIFT" if i==2 else "%s   /   %d"%[preload("res://actor.gd").GUNS[i+1][0].to_upper(),[650,800][i]]
		if i == 2:
			block(p+Vector3.UP*1.17,Vector3(2,2.34,0.77),STEEL,true)
			p.z += 0.39
			var panel := Sprite3D.new()
			panel.texture = preload("res://art/night.webp")
			panel.pixel_size = 2.34 / panel.texture.get_height()
			panel.position = p+Vector3(0,1.17,0.09)
			add_child(panel)
			vendor = panel
			outfitter.cabinet(self,p)
			vendor_sign = sign_at("",p+Vector3(0,2.53,0.22),color)
			vendor_sign.pixel_size = 0.0016
			continue
		wall_displays.append(outfitter.wall(self,p,i+1,color))
		var price = sign_at(title,p+Vector3(0,2.103,0.15),color)
		price.pixel_size = 0.0018
		wall_displays.append(price)
		var ammo_sign = sign_at("",p+Vector3(0,0.919,0.152),color)
		ammo_sign.pixel_size = 0.0014
		ammo_signs.append(ammo_sign)
		wall_displays.append(ammo_sign)

func fit_gate(i: int):
	var root := Node3D.new()
	add_child(root)
	var width := 4.0
	var leaves := []
	for side in [-1,1]:
		var leaf := Node3D.new()
		root.add_child(leaf)
		leaf.position.x = side*width*0.5
		var middle: float = -side*width*0.25
		var door = block(Vector3(middle,1.83,0),Vector3(width*0.5,3.66,0.21),STEEL,true)
		door.reparent(leaf,false)
		door.visible = false
		var shield := kit.mount(leaf,kit.BULKHEAD,Vector3.ZERO,AMBER)
		if side>0: shield.rotation.y = PI
		var label = sign_at("UNLOCK" if side<0 else "%d PTS"%door_price(),Vector3(middle,1.75,0.24),Color("ffbd77"))
		label.pixel_size = 0.00272
		label.reparent(leaf,false)
		var reverse := label.duplicate() as Label3D
		reverse.position.z *= -1
		reverse.rotation.y = PI
		leaf.add_child(reverse)
		box_in(root,Vector3(side*width*0.49,1.8,0.15),Vector3(0.21,3.6,0.32),BLACK)
		var strip := box_in(root,Vector3(side*width*0.49,1.8,0.32),Vector3(0.054,2.53,0.02),AMBER,true)
		var lit := box_in(root,strip.position,Vector3(0.054,2.53,0.02),ICE,true)
		lit.hide()
		leaves.append([leaf,door.get_child(0),strip,lit,side,label,reverse])
	box_in(root,Vector3(0,3.36,0.38),Vector3(width,0.54,0.29),BLACK)
	box_in(root,Vector3(0,3.15,0.54),Vector3(2.65,0.04,0.03),ICE,true)
	var header = sign_at("0%d   /   %s"%[i+1,ZONES[i+1]],Vector3(0,3.42,0.54),ICE)
	header.pixel_size = 0.00255
	header.reparent(root,false)
	root.position = GATES[i]
	root.rotation.y = ANGLES[i]
	var motor := AudioStreamPlayer3D.new()
	gates.append([leaves,motor,0.0])
	root.add_child(motor)
	motor.unit_size = 8
	motor.stream = motor_sound()

func motor_sound() -> AudioStreamWAV:
	var stream := AudioStreamWAV.new()
	stream.format = AudioStreamWAV.FORMAT_16_BITS
	stream.mix_rate = 22050
	var samples := PackedByteArray()
	samples.resize(22050*3)
	var phase := 0.0
	for i in 33075:
		var t := i/22050.0
		var speed := sin(PI*clampf((t-0.17)/1.03,0,1))
		var clack := exp(-22*t)+exp(-37*absf(t-0.14))+exp(-22*absf(t-1.2))
		phase += TAU*(55+89*speed)/22050
		var hum := sin(phase)+0.26*sin(phase*3.03)
		var v := hum*(0.13*speed+0.29*clack)+randf_range(-1,1)*(0.07*speed+0.45*clack)
		samples.encode_s16(i*2,roundi(clampf(v,-1,1)*32000))
	stream.data = samples
	return stream

func set_doors(mask: int):
	if mask==opened:
		return
	for i in gates.size():
		if (mask^opened)&(1<<i):
			var gate: Array = gates[i]
			gate[2] = 0.0
			if mask&(1<<i):
				gate[1].play()
			else:
				gate[1].stop()
			pose_gate(i,mask)
	opened = mask
	var cost := "%d PTS"%door_price()
	for gate in gates:
		gate[0][1][5].text = cost
		gate[0][1][6].text = cost

func pose_gate(i: int,mask: int):
	var t := smoothstep(0.17,1.2,gates[i][2])
	for parts in gates[i][0]:
		var leaf: Node3D = parts[0]
		leaf.visible = t<1.0
		parts[5].visible = not (mask&(1<<i))
		parts[6].visible = parts[5].visible
		leaf.position.x = parts[4]*(2.0+2.14*t)
		parts[1].collision_layer = 0 if t>=1.0 else 1
		parts[2].visible = not (mask&(1<<i))
		parts[3].visible = not parts[2].visible

func advance(dt: float):
	lighting.advance(dt)
	exterior.advance(dt,powered)
	outfitter.advance(dt)
	for arm in scopes:
		arm.rotation.z -= dt*1.6
	for i in gates.size():
		if (opened&(1<<i)) and gates[i][2]<1.2:
			gates[i][2] += dt
			pose_gate(i,opened)

func box_in(root: Node3D, pos: Vector3, dims: Vector3, color: Color, glow:=false) -> MeshInstance3D:
	var mesh = block(pos,dims,color,false,0,glow)
	mesh.reparent(root,false)
	return mesh

func fit_vent(i: int):
	var point: Vector3 = VENTS[i]
	var root := Node3D.new()
	add_child(root)
	root.position = Vector3(point.x,point.y-0.1,point.z+signf(point.z)*(0.61 if i<4 else 0.79))
	root.rotation.y = PI if point.z>0 else 0
	vent_roots.append(root)
	lighting.wash(self,root,sector(point))
	colony.build(root,i,shell,spore)
	kit.mount(root,kit.INTAKE,Vector3.ZERO,ICE)
	var slide := Node3D.new()
	root.add_child(slide)
	slide.position.y = 1.11
	slides.append(slide)
	clearance.append(0.0)
	kit.mount(slide,kit.INTAKE,Vector3.ZERO,ICE,"Pump")
	var rotor := kit.mount(slide,kit.INTAKE,Vector3(0,0,0.02),ICE,"Slide")
	blades.append(rotor)
	var tag = sign_at("AIR RETURN   /   %02d"%(i+1),Vector3(0,2.33,0.23),Color.WHITE)
	tag.pixel_size = 0.0017
	tag.reparent(root,false)
	alarms.append(box_in(root,Vector3(0,2.12,0.18),Vector3(1.8,0.06,0.06),Color("ff3510"),true))
	var light := OmniLight3D.new()
	root.add_child(light)
	light.position = Vector3(0,1.33,0.41)
	light.light_color = Color("ff3e1a")
	light.omni_range = 3.5
	lights.append(light)
	var plates := []
	for k in 3:
		var panel := kit.mount(root,kit.INTAKE,Vector3(0,0.38+k*0.67,0.23),ICE,"Magazine")
		plates.append(panel)
	shutters.append(plates)

func show_vents(seals: Array, pressure: Array,dt: float):
	var pulse := 0.5+0.5*sin(Time.get_ticks_msec()*0.015)
	for i in VENTS.size():
		var active: bool = pressure[i]>0
		# Withdraw the fan and grille together during the last pressure interval.
		# The rest timer leaves clearance for the last foot after release.
		if seals[i]>0 or dt==0:
			clearance[i] = 0.0
		elif active:
			clearance[i] = 0.92
		else:
			clearance[i] = maxf(0.0,clearance[i]-dt)
		var open := smoothstep(0.0,0.42,clearance[i])
		if active:
			open = 1.0-smoothstep(0.14,0.59,pressure[i]) if seals[i]==0 else 0.0
		slides[i].position.y = 1.11-2.02*open
		slides[i].visible = open<0.99
		alarms[i].visible = active
		lights[i].light_energy = 2.0+pulse*5 if active else 0.23
		blades[i].rotation.z += dt*(6 if active else 1.5)
		for j in 3:
			var plate: Node3D = shutters[i][j]
			plate.visible = seals[i]>j
			plate.position.z = 0.23+(pulse*0.065 if active and seals[i]==j+1 else 0.0)


const BREAKER := Vector3(0,0,21.35)
var breaker := preload("res://breaker.gd").new()
var powered := false
var grid_sign: Label3D
var vendor_sign: Label3D
var vendor: Sprite3D

func at_breaker(pos: Vector3) -> bool:
	return not powered and accessible(BREAKER) and pos.distance_to(BREAKER)<2.25

func facing_breaker(p: Node3D) -> bool:
	var offset := BREAKER-p.position
	return at_breaker(p.position) and offset.z>0.65 and absf(offset.x)<1.1 and -p.basis.z.dot(offset.normalized())>0.76

func set_power(on: bool):
	if power_glow:
		power_glow.visible = on
	shield_sign.text = "PLASMA SHIELD    /    %d PTS"%SHIELD_PRICE if on else "OFFLINE    /    POWER HALL"
	shield_sign.modulate = ICE if on else AMBER
	emitter.visible = on
	emitter_light.visible = on
	powered = on
	lighting.set_power(on)
	grid_sign.text = "GRID ONLINE" if on else "RESTORE POWER"
	grid_sign.modulate = LIME if on else AMBER
	vendor_sign.text = "950 PTS" if on else "OFFLINE   /   POWER HALL"
	vendor_sign.modulate = Color("e6bcff") if on else AMBER
	outfitter.live.visible = on
	vendor.modulate = Color.WHITE if on else Color("575767")

var colony := preload("res://growth.gd").new()
var power_glow: Node3D
var shell := StandardMaterial3D.new()
var spore := StandardMaterial3D.new()

# Aegis Foundry occupies the north wall of Garrison. Its only door opens south.
func build_foundry():
	var cyan := Color("38ecff")
	var blue := Color("4660c8")
	block(Vector3(-22,-0.15,-16),Vector3(20,0.3,16),DECK)
	block(Vector3(-22,8.1,-16),Vector3(20,0.2,16),BLACK)
	block(Vector3(-22,4,-24),Vector3(20,8,0.32),CONCRETE)
	viewport_wall(Vector3(-32,0,-16),PI/2,16,13.8,4.2,5.1)
	# Long Range already provides the east partition up to z = -22.
	block(Vector3(-12,4,-23),Vector3(0.32,8,2),CONCRETE)
	window(Vector3(-31.79,4.2,-16),PI/2,13.8,5.1)
	for z in [-11.0,-16.0,-21.0]:
		block(Vector3(-22,7.55,z),Vector3(20,0.66,0.52),STEEL,false)
		block(Vector3(-22,7.2,z),Vector3(13.4,0.042,0.08),blue,false,0,true)
	for side in [-1,1]:
		var x: float = -22+side*4.55
		lamp(Vector3(x,6.95,-12),ICE)
		lamp(Vector3(x,6.95,-20),Color("907eff"))
		block(Vector3(-22+side*1.9,0.012,-14.6),Vector3(0.065,0.015,12.7),cyan,false,0,true)
		# Induction columns form two loops around the central aisle.
		var core := Vector3(x,0,-15.6)
		block(core+Vector3.UP*4,Vector3(1.6,8,1.6),BLACK)
		for n in 6:
			var y := 0.97+1.14*n
			block(core+Vector3.UP*y,Vector3(1.82,0.25,1.82),STEEL,false)
			block(core+Vector3.UP*(y+0.17),Vector3(1.74,0.055,1.74),cyan if n%2==0 else blue,false,0,true)
		for dx in [-0.75,0.75]:
			block(core+Vector3(dx,4,0.89),Vector3(0.22,8,0.22),STEEL,false)
			block(core+Vector3(dx,4,1.01),Vector3(0.047,5.4,0.04),AMBER,false,0,true)
		for j in 9:
			block(Vector3(-22+side*2.14,0.014,-10-j*1.1),Vector3(0.28,0.02,0.088),AMBER,false).rotation.y = side*0.48
		block(Vector3(x,4,-23.55),Vector3(0.45,8,0.65),STEEL)
		block(Vector3(x,4,-23.17),Vector3(0.064,6.1,0.09),cyan,false,0,true)
	# A floating shield insignia inside a segmented induction ring.
	var focus := SHIELD_STATION+Vector3.UP*3.38
	block(Vector3(-22,4,-23.59),Vector3(7.8,7.85,0.48),BLACK,false)
	sign_at("05    /    AEGIS FOUNDRY",Vector3(-22,6.43,-23.26),ICE).pixel_size = 0.0051
	for i in 24:
		var a := i*TAU/24
		var radial := Vector3(cos(a),sin(a),0)
		block(focus+radial*2.0,Vector3(0.44,0.48,0.45),STEEL,false).rotation.z = a
		block(focus+radial*1.83+Vector3.BACK*0.23,Vector3(0.085,0.42,0.06),blue if i%3 else cyan,false,0,true).rotation.z = a
	emitter = Node3D.new()
	add_child(emitter)
	emitter.position = focus
	var points := [Vector2(0,1.13),Vector2(0.93,0.75),Vector2(0.78,-0.34),Vector2(0,-1.13),Vector2(-0.78,-0.34),Vector2(-0.93,0.75)]
	for i in points.size():
		var a: Vector2 = points[i]
		var b: Vector2 = points[(i+1)%points.size()]
		var mid := (a+b)*0.5
		box_in(emitter,Vector3(mid.x,mid.y,0),Vector3(a.distance_to(b)+0.04,0.082,0.095),cyan,true).rotation.z = (b-a).angle()
	for i in 3:
		for side in [-1,1]:
			box_in(emitter,Vector3(0.226*side,0.46-i*0.32,0),Vector3(0.51,0.095,0.08),ICE,true).rotation.z = 0.41*side
	emitter_light = OmniLight3D.new()
	emitter_light.position = focus+Vector3(0,-1,0.82)
	emitter_light.light_color = cyan
	emitter_light.light_energy = 4.8
	emitter_light.omni_range = 6
	add_child(emitter_light)
	block(SHIELD_STATION+Vector3.UP*0.66,Vector3(3.24,1.32,1.14),STEEL)
	block(SHIELD_STATION+Vector3(0,0.94,0.59),Vector3(3.18,0.63,0.08),BLACK,false)
	shield_sign = sign_at("",SHIELD_STATION+Vector3(0,0.97,0.65),ICE)
	shield_sign.pixel_size = 0.00235
	for side in [-1,1]:
		block(SHIELD_STATION+Vector3(side*1.42,0.91,0.67),Vector3(0.052,0.51,0.046),cyan,false,0,true)
	preload("res://aegis.gd").new().build(self)
