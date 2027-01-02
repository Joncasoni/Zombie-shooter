extends RefCounted

const Armory := preload("res://armory.gd")
const Actor := preload("res://actor.gd")
const FRAME := Color("394956")
const RIM := Color("899da5")
const DARK := Color("101922")
const BRASS := Color("ac6335")
const UV_LIGHT := Color("ae64ff")
var batches := {}
var models := {}
const Cyber := preload("res://cyber.gd")
var display := MeshInstance3D.new()
var readout := Label3D.new()
var live := Node3D.new()
var offered := -1
var clock := 0.0
var tint := ShaderMaterial.new()

# Bake the same guns used in first person into stationary display meshes.
func collect(node: Node3D, pose: Transform3D, groups: Dictionary):
	for child in node.get_children():
		var tx: Transform3D = pose*child.transform
		if child is MeshInstance3D:
			var material: Material = child.material_override
			if not groups.has(material):
				var st := SurfaceTool.new()
				st.begin(Mesh.PRIMITIVE_TRIANGLES)
				groups[material] = st
			groups[material].append_from(child.mesh,0,tx)
		elif child is Node3D:
			collect(child,tx,groups)

func model(gun: int) -> ArrayMesh:
	if not models.has(gun):
		var source := Armory.new()
		source.build(gun,Actor.RARITY[gun])
		var groups := {}
		collect(source,Transform3D(Basis(Vector3.UP,-PI/2),Vector3.ZERO),groups)
		var baked := ArrayMesh.new()
		for material in groups:
			var finish: Material = material
			if material is ShaderMaterial and material.shader==preload("res://service.gdshader"):
				finish = material.duplicate()
				finish.set_shader_parameter("rack",true)
			groups[material].set_material(finish)
			groups[material].commit(baked)
		source.free()
		models[gun] = baked
	return models[gun]

func fit(item: MeshInstance3D, gun: int, center: Vector3, width: float, height: float):
	item.mesh = Cyber.kit.geometry(Cyber.MODEL,"Frame") if gun==Actor.CYBER else model(gun)
	var bounds := item.mesh.get_aabb()
	var scale := minf(width/bounds.size.x,height/bounds.size.y)
	item.scale = Vector3.ONE*scale
	item.position = center-bounds.get_center()*scale
	item.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF

func slab(at: Vector3, size: Vector3, color: Color, angle:=0.0, lit:=false):
	var key := [color,lit]
	if not batches.has(key):
		batches[key] = []
	batches[key].append(Transform3D(Basis(Vector3.BACK,angle).scaled_local(size),at))

func bake(root: Node3D):
	for key in batches:
		var surface := StandardMaterial3D.new()
		surface.albedo_color = key[0]
		surface.metallic = 0.53
		surface.roughness = 0.44
		surface.emission_enabled = key[1]
		surface.emission = key[0]
		var group := MultiMeshInstance3D.new()
		var batch := MultiMesh.new()
		batch.transform_format = MultiMesh.TRANSFORM_3D
		batch.mesh = BoxMesh.new()
		batch.instance_count = batches[key].size()
		for i in batch.instance_count:
			batch.set_instance_transform(i,batches[key][i])
		group.multimesh = batch
		group.material_override = surface
		group.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		root.add_child(group)
	batches.clear()

func lamp(root: Node3D, at: Vector3, hue: Color, power: float):
	var light := OmniLight3D.new()
	light.position = at
	light.light_color = hue
	light.omni_range = 2.15
	light.light_energy = power
	root.add_child(light)

func wall(station: Node3D, pos: Vector3, gun: int, hue: Color):
	var rack := Node3D.new()
	station.add_child(rack)
	rack.position = pos
	slab(Vector3(0,1.49,0),Vector3(1.94,1.52,0.14),FRAME)
	slab(Vector3(0,1.49,0.085),Vector3(1.78,1.39,0.04),DARK)
	for i in 11:
		slab(Vector3(0,1.11+i*0.08,0.11),Vector3(1.68,0.014,0.012),FRAME)
	for side in [-1,1]:
		var x: float = side*0.895
		slab(Vector3(x,1.49,0.14),Vector3(0.09,1.52,0.14),RIM)
		slab(Vector3(x,1.49,0.217),Vector3(0.056,1.13,0.024),DARK)
		for k in 5:
			slab(Vector3(x,1.09+0.2*k,0.235),Vector3(0.022,0.168,0.018),hue,0,true)
		for y in [0.85,2.12]:
			slab(Vector3(x,y,0.212),Vector3(0.164,0.19,0.062),FRAME)
			slab(Vector3(x,y,0.25),Vector3(0.068,0.068,0.018),RIM,PI/4)
		for i in 4:
			slab(Vector3(side*(0.55+i*0.072),0.92,0.119),Vector3(0.036,0.096,0.025),hue,side*0.39)
		slab(Vector3(side*0.42,1.52,0.128),Vector3(0.058,0.79,0.042),FRAME)
		slab(Vector3(side*0.42,1.44,0.203),Vector3(0.098,0.056,0.146),RIM)
	for y in [1.044,1.978]:
		slab(Vector3(0,y,0.16),Vector3(1.75,0.064,0.12),FRAME)
		slab(Vector3(0,y,0.224),Vector3(1.58,0.014,0.014),hue,0,true)
	bake(rack)
	var sample := MeshInstance3D.new()
	rack.add_child(sample)
	fit(sample,gun,Vector3(0,1.53,0.296),1.52,0.746)
	lamp(rack,Vector3(-0.26,1.84,0.81),Color("dfedff"),0.95)

	return rack

func cabinet(station: Node3D, pos: Vector3):
	var case := Node3D.new()
	station.add_child(case)
	case.position = pos
	case.add_child(live)
	slab(Vector3(0,2.53,0.087),Vector3(1.8,0.30,0.18),DARK)
	slab(Vector3(0,2.69,0.09),Vector3(1.81,0.026,0.19),BRASS)
	for side in [-1,1]:
		var x: float = side*0.868
		slab(Vector3(x,1.17,0.035),Vector3(0.175,2.34,0.19),DARK)
		slab(Vector3(x,1.17,0.149),Vector3(0.115,2.28,0.051),BRASS)
		slab(Vector3(x,1.17,0.182),Vector3(0.07,2.19,0.037),DARK)
		for k in 9:
			slab(Vector3(x,0.17+0.25*k,0.21),Vector3(0.132,0.048,0.026),BRASS)
		for y in [0.09,0.71,1.49,2.24]:
			slab(Vector3(x,y,0.204),Vector3(0.23,0.14,0.074),FRAME)
			slab(Vector3(x,y,0.255),Vector3(0.074,0.074,0.035),BRASS,PI/4)
	slab(Vector3(0,1.032,0.116),Vector3(1.57,0.794,0.05),DARK)
	for y in [0.64,1.43,2.34]:
		slab(Vector3(0,y,0.136),Vector3(1.68,0.064,0.148),BRASS)
		slab(Vector3(0,y,0.217),Vector3(1.56,0.02,0.021),RIM)
	for i in 15:
		slab(Vector3((i-7)*0.103,0.55,0.159),Vector3(0.059,0.122,0.046),FRAME,0.26)
	bake(case)
	for side in [-1,1]:
		for i in 8:
			slab(Vector3(side*0.868,0.292+i*0.25,0.209),Vector3(0.034,0.167,0.021),UV_LIGHT,0,true)
	for y in [0.69,1.39,2.36]:
		slab(Vector3(0,y,0.246),Vector3(1.47,0.013,0.018),UV_LIGHT,0,true)
	bake(live)
	lamp(live,Vector3(0,1.9,0.69),UV_LIGHT,1.55)
	live.add_child(display)
	live.add_child(readout)
	readout.position = Vector3(-0.074,0.793,0.224)
	readout.font_size = 64
	readout.pixel_size = 0.00113
	readout.outline_size = 5
	tint.shader = preload("res://preview.gdshader")
	display.material_override = tint

func preview(gun: int):
	if not live.visible or gun==offered or gun<1 or (gun>=Actor.GUNS.size() and gun!=Actor.CYBER):
		return
	offered = gun
	var tier: int = Actor.Rarity.RARE if gun==Actor.CYBER else Actor.RARITY[gun]
	var hue: Color = Actor.TINTS[tier]
	readout.text = "CYBER GRENADES   /   ×2" if gun==Actor.CYBER else (Actor.TIERS[tier]+"   /   "+Actor.GUNS[gun][0]).to_upper()
	readout.modulate = hue
	tint.set_shader_parameter("hue",hue)
	fit(display,gun,Vector3(0,1.117,0.297),1.285,0.414)

func advance(dt: float):
	if not live.visible or offered<1:
		return
	clock = fmod(clock+dt*1.6,TAU)
	display.rotation.y = 0.16*sin(clock)
	display.position = Vector3(0,1.117+0.018*sin(clock*2),0.297)-display.basis*display.mesh.get_aabb().get_center()
