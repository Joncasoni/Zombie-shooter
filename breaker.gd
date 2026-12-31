extends Node3D

const DURATION := 0.76
const DARK := Color("101922")
const METAL := Color("617582")
const PAINT := Color("e5731f")
const STRIPE := Color("ffbb46")
const GLOVE := Color("344653")
const RUBBER := Color("171f27")
var pivot := Node3D.new()
var glove := Node3D.new()
var sleeve := Node3D.new()
var live := Node3D.new()
var fingers := []
var owner_id := 0
var elapsed := 0.0
var travel := 0.0
var reach := 0.0
var materials := {}

func part(parent: Node3D, pos: Vector3, size: Vector3, color: Color, roundness:=0, glow:=false):
	var item := MeshInstance3D.new()
	if roundness==1:
		var cylinder := CylinderMesh.new()
		cylinder.top_radius = 0.5
		cylinder.bottom_radius = 0.5
		cylinder.height = 1
		item.mesh = cylinder
	elif roundness==2:
		item.mesh = SphereMesh.new()
	else:
		item.mesh = BoxMesh.new()
	if not materials.has(color):
		var mat := StandardMaterial3D.new()
		mat.albedo_color = color
		mat.metallic = 0.46 if color==METAL else 0.08
		mat.roughness = 0.56
		mat.emission_enabled = glow
		mat.emission = color
		materials[color] = mat
	item.material_override = materials[color]
	item.position = pos
	item.scale = size
	parent.add_child(item)
	return item

func axle(parent: Node3D, pos: Vector3, length: float, diameter: float, color: Color):
	part(parent,pos,Vector3(diameter,length,diameter),color,1).rotation.z = PI/2

func _ready():
	var work_light := OmniLight3D.new()
	work_light.position = Vector3(0.42,1.93,-1.15)
	work_light.light_color = Color("ffdeb7")
	work_light.omni_range = 2.15
	work_light.light_energy = 1.45
	add_child(work_light)
	add_child(pivot)
	add_child(live)
	add_child(glove)
	add_child(sleeve)
	pivot.position = Vector3(0,1.27,-0.24)
	part(self,Vector3(0,1.26,-0.125),Vector3(0.89,1.26,0.085),DARK)
	axle(pivot,Vector3.ZERO,0.74,0.15,METAL)
	for side in [-1,1]:
		var x: float = side*0.29
		part(self,Vector3(x,1.27,-0.18),Vector3(0.12,0.31,0.19),METAL)
		part(pivot,Vector3(x,0,-0.18),Vector3(0.075,0.094,0.39),PAINT)
		part(pivot,Vector3(x,0.05,-0.2),Vector3(0.04,0.01,0.24),STRIPE)
		axle(pivot,Vector3(x,0,-0.36),0.098,0.123,PAINT)
		axle(pivot,Vector3(x*1.18,0,-0.36),0.022,0.074,METAL)
		for y in [0.71,1.81]:
			part(self,Vector3(side*0.38,y,-0.17),Vector3.ONE*0.043,METAL,2)
		for i in 3:
			part(self,Vector3(side*0.077,1.17+i*0.15,-0.18),Vector3(0.18,0.037,0.018),STRIPE,0,true).rotation.z = side*0.55
	axle(pivot,Vector3(0,0,-0.36),0.54,0.075,RUBBER)
	for i in range(-10,11):
		axle(pivot,Vector3(i*0.022,0,-0.36),0.008,0.08,GLOVE)
	part(live,Vector3(0,0.75,-0.18),Vector3(0.52,0.05,0.02),Color("43ffac"),0,true)
	part(glove,Vector3(0,0.01,-0.054),Vector3(0.16,0.117,0.104),GLOVE,2)
	part(glove,Vector3(0,0.016,-0.097),Vector3(0.115,0.063,0.024),METAL)
	part(glove,Vector3(0.068,-0.026,-0.014),Vector3(0.05,0.051,0.115),RUBBER,2).rotation.x = 0.4
	for i in 4:
		var finger := Node3D.new()
		glove.add_child(finger)
		finger.position = Vector3(i*0.035-0.053,0.044,-0.037)
		part(finger,Vector3(0,0.009,0.023),Vector3(0.04,0.044,0.087),GLOVE,2)
		part(finger,Vector3(0,-0.013,0.08),Vector3(0.037,0.074,0.039),RUBBER,2)
		fingers.append(finger)
	part(sleeve,Vector3(0,0.49,0),Vector3(0.133,0.95,0.133),RUBBER,1)
	# Segmented bracer, with a flexible section below the wrist.
	for i in 4:
		part(sleeve,Vector3(0,0.16+i*0.14,0),Vector3.ONE*(0.19-i*0.009),GLOVE,1).scale.y = 0.125
	for i in 3:
		part(sleeve,Vector3(0,0.67+i*0.043,0),Vector3(0.145,0.024,0.145),DARK,1)
	part(sleeve,Vector3(0,0.46,-0.078),Vector3(0.085,0.35,0.034),DARK)
	part(sleeve,Vector3(0,0.46,-0.098),Vector3(0.063,0.29,0.01),METAL)
	for i in 3:
		part(sleeve,Vector3(0,0.49+i*0.034,-0.105),Vector3(0.044,0.016,0.006),STRIPE,0,true)
	part(sleeve,Vector3(0,0.85,0),Vector3(0.15,0.15,0.15),RUBBER,1)
	part(sleeve,Vector3(0,0.8,0),Vector3(0.153,0.023,0.153),PAINT,1)
	reset()

func reset():
	owner_id = 0
	elapsed = 0
	reach = 0
	travel = 0
	pose(false,false,0)

func pose(on: bool, local: bool, dt: float):
	live.visible = on
	var target := 1.0 if on else smoothstep(0.28,DURATION,elapsed)
	travel = move_toward(travel,target,dt*6)
	pivot.rotation.x = lerpf(1.08,-1.08,travel)
	reach = move_toward(reach,1.0 if local else 0.0,dt*4.6)
	glove.visible = reach>0
	sleeve.visible = glove.visible
	if not glove.visible:
		return
	var grip := pivot.transform * Vector3(-0.068,0,-0.36)
	glove.position = Vector3(-0.39,0.87,-0.9).lerp(grip,smoothstep(0,1,reach))
	for finger in fingers:
		finger.rotation.x = -0.85*(1.0-smoothstep(0.7,1,reach))
	sleeve.position = Vector3(-0.34,0.96,-1.21)
	var line := glove.position-sleeve.position
	sleeve.basis = Basis(Quaternion(Vector3.UP,line.normalized())).scaled_local(Vector3(1,line.length(),1))
