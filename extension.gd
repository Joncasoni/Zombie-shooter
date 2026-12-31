extends RefCounted

const BENCH := preload("res://art/armory/bench.glb")
const LOCKER := preload("res://art/armory/locker.glb")
const RAIL := preload("res://art/armory/rail.glb")
const SUIT := Color("6fedff")
const WARN := Color("ff9138")
const GUIDE := Color("adffbd")

# Solid shells participate in the station's static navigation bake.
func blocker(s, point: Vector3, size: Vector3):
	var body := StaticBody3D.new()
	var shape := CollisionShape3D.new()
	var box := BoxShape3D.new()
	box.size = size
	shape.shape = box
	body.add_child(shape)
	body.position = point
	s.add_child(body)

func place(s, packed: PackedScene, point: Vector3, yaw: float) -> Node3D:
	var item: Node3D = packed.instantiate()
	item.position = point
	item.rotation.y = yaw
	s.add_child(item)
	return item

func spill(s, pos: Vector3, tint: Color, radius: float, power: float):
	var light := OmniLight3D.new()
	light.position = pos
	light.omni_range = radius
	light.light_energy = power
	light.light_color = tint
	s.add_child(light)

func suit(s, point: Vector3, yaw: float):
	var forward := Vector3.BACK.rotated(Vector3.UP,yaw)
	place(s,LOCKER,point,yaw)
	var size := Vector3(2.3,2.65,1.1) if yaw==PI else Vector3(1.1,2.65,2.3)
	blocker(s,point+Vector3.UP*1.325,size)
	s.sign_at("PRESSURE SUIT",point+Vector3.UP*2.52+forward*0.56,SUIT,yaw).pixel_size = 0.00164
	spill(s,point+Vector3.UP*1.97+forward*0.98,SUIT,3.35,1.68)

func room(s, center: Vector3, width: float, tint: Color):
	s.block(center+Vector3.DOWN*0.15,Vector3(width,0.3,12),s.DECK)
	s.block(center+Vector3.UP*8.1,Vector3(width,0.2,12),s.BLACK)
	for side in [-1.0,1.0]:
		s.block(center+Vector3(side*(width*0.5-1.4),7.48,0),Vector3(0.4,0.55,12),s.STEEL,false)
		for z in [-3.0,3.0]:
			s.lamp(center+Vector3(side*width*0.254,6.8,z),tint if z>0 else Color("dfeaff"))
	for z in [-4.75,0.0,4.75]:
		s.block(center+Vector3(0,7.41,z),Vector3(width,0.56,0.65),s.STEEL,false)
		s.block(center+Vector3(0,7.11,z),Vector3(width-1.8,0.04,0.107),tint,false,0,true)

# Positive local Z always faces the exterior deck.
func airlock(s, pos: Vector3, yaw: float, width: float, destination: String):
	var root := Node3D.new()
	s.add_child(root)
	root.position = pos
	root.rotation.y = yaw
	var wall := width*0.5-2.0
	for side in [-1.0,1.0]:
		var bulkhead = s.block(Vector3(side*(2+wall/2),4,0),Vector3(wall,8,0.46),s.CONCRETE)
		bulkhead.reparent(root,false)
	var top = s.block(Vector3(0,5.83,0),Vector3(4,4.34,0.46),s.STEEL)
	top.reparent(root,false)
	for face in [-1.0,1.0]:
		s.box_in(root,Vector3(0,3.97,face*0.32),Vector3(5.16,0.6,0.31),s.BLACK)
		s.box_in(root,Vector3(0,4.29,face*0.34),Vector3(5.28,0.044,0.29),WARN,true)
		var text := destination if face>0 else "EVA    /    SUIT REQUIRED"
		var label = s.sign_at(text,Vector3(0,3.97,face*0.494),SUIT if face>0 else WARN,0 if face>0 else PI)
		label.pixel_size = 0.00325
		label.reparent(root,false)
		for side in [-1.0,1.0]:
			s.box_in(root,Vector3(side*2.23,1.82,face*0.36),Vector3(0.46,3.66,0.31),s.BLACK)
			s.box_in(root,Vector3(side*2.07,1.82,face*0.522),Vector3(0.065,3.48,0.05),SUIT,true)
			for i in 7:
				s.box_in(root,Vector3(side*2.30,0.30+i*0.50,face*0.53),Vector3(0.222,0.205,0.05),WARN).rotation.z = side*0.41
			s.box_in(root,Vector3(2.96*side,4.0,face*0.28),Vector3(0.30,8.0,0.13),s.STEEL)
			s.box_in(root,Vector3(2.96*side,4.0,face*0.36),Vector3(0.056,6.82,0.03),SUIT,true)
			# Runway stripes end well inside the room, leaving clear floor at the gate.
			s.box_in(root,Vector3(1.76*side,0.007,face*2.75),Vector3(0.078,0.012,5.5),WARN)
			for k in 5:
				s.box_in(root,Vector3(side*1.46,0.008,face*(0.45+k*0.83)),Vector3(0.42,0.015,0.11),WARN).rotation.y = -side*0.42
	spill(s,pos+Vector3.UP*3,SUIT,5.8,2.4)

func railing(s, midpoint: Vector3, length: float, yaw: float):
	var count := ceili(length/4.0)
	var step := length/count
	for i in count:
		var offset := Vector3.RIGHT.rotated(Vector3.UP,yaw)*((i+0.5)*step-length*0.5)
		var segment := place(s,RAIL,midpoint+offset,yaw)
		segment.scale.x = step/4.0
	var size := Vector3(length,3,0.2) if yaw==0 else Vector3(0.2,3,length)
	blocker(s,midpoint+Vector3.UP*1.5,size)

func build(s):
	room(s,Vector3(22,0,14),20,Color("ffbe80"))
	room(s,Vector3(0,0,28),16,Color("86c9ff"))
	s.block(Vector3(-8,4,28),Vector3(0.32,8,12),s.CONCRETE)
	airlock(s,Vector3(22,0,20),0,20,"WORKSHOP")
	airlock(s,Vector3(8,0,28),PI/2,12,"SUIT BAY")
	place(s,BENCH,Vector3(30.95,0,14),-PI/2)
	blocker(s,Vector3(30.95,0.52,14),Vector3(1.25,1.04,3.6))
	blocker(s,Vector3(31.43,1.80,14),Vector3(0.28,1.52,3.6))
	spill(s,Vector3(29.36,2.56,14),Color("ffcd92"),4.5,2.05)
	suit(s,Vector3(26,0,19.28),PI)
	suit(s,Vector3(7.25,0,25),-PI/2)
	s.cargo(Vector3(16,0,11.2),WARN)
	s.cargo(Vector3(17.65,0,17.25),WARN)
	s.cargo(Vector3(-3,0,30.8),SUIT)
	s.cargo(Vector3(2.5,0,25.5),SUIT)
	# The missing NW rectangle belongs to Power Hall. Keep one continuous
	# world-space texture across the seam between both outdoor slabs.
	var deck := StandardMaterial3D.new()
	deck.albedo_texture = preload("res://art/grate.webp")
	deck.uv1_triplanar = true
	deck.uv1_world_triplanar = true
	deck.uv1_scale = Vector3.ONE*0.49
	deck.metallic = 0.42
	deck.roughness = 0.55
	deck.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS_ANISOTROPIC
	s.block(Vector3(20,-0.15,28),Vector3(24,0.3,12),s.DECK).material_override = deck
	s.block(Vector3(22,-0.15,21),Vector3(20,0.3,2),s.DECK).material_override = deck
	railing(s,Vector3(20,0,33.88),24,0)
	railing(s,Vector3(31.88,0,27),14,PI/2)
	s.cargo(Vector3(15,0,24.7),WARN)
	s.cargo(Vector3(27,0,24),SUIT)
	s.cargo(Vector3(25,0,30.8),WARN)
	s.cargo(Vector3(17.5,0,31.6),SUIT)
	for x in [12.0,20.0,28.0]:
		spill(s,Vector3(x,2.51,32.8),Color("ffba72"),6.6,3.8)
	for x in [12.0,16.0,20.0,24.0,28.0]:
		s.block(Vector3(x,0.002,28),Vector3(0.055,0.004,11.84),s.BLACK,false)
	s.block(Vector3(20,0.008,33.43),Vector3(23.5,0.01,0.108),WARN,false)
	s.block(Vector3(31.43,0.008,27),Vector3(0.108,0.01,13.5),WARN,false)
