extends Node3D

const Armory = preload("res://armory.gd")
const CYAN := Color("00cfe8")
const GLOVE := Color("242937")
var grip := Armory.new()
var sleeve := Node3D.new()
var plasma := Node3D.new()

func build():
	add_child(grip)
	grip.add_child(grip.slider)
	add_child(sleeve)
	grip.add_child(preload("res://art/armory/fieldknife.glb").instantiate())
	grip.shell(Vector3(0.034,0,-0.014),0.103,0.122,0.092,0.021,GLOVE)
	for i in 4:
		var y := 0.046-i*0.029
		grip.shell(Vector3(0,y,0.026),0.099-i*0.005,0.028,0.065,0.01,GLOVE)
		grip.shell(Vector3(-0.019,y,0.058),0.042,0.021,0.009,0.006,Armory.GRAPHITE)
	grip.shell(Vector3(0.034,0.02,0.058),0.042,0.09,0.038,0.012,Armory.BLACK).rotation.z = -0.59
	grip.shell(Vector3(0,0,0.18),0.132,0.122,0.32,0.027,GLOVE,sleeve)
	grip.barrel(Vector3(0,0,0.04),0.074,0.053,Armory.GRAPHITE,false,sleeve)
	grip.barrel(Vector3(0,0,0.045),0.075,0.006,CYAN,true,sleeve)
	build_sword()
	pose(0)

func pose(progress: float, powered:=false):
	grip.visible = not powered
	sleeve.visible = not powered
	plasma.visible = powered
	bracer.visible = powered
	if powered:
		sword_pose(progress)
		return
	var draw := smoothstep(0.0,0.19,progress)
	var cut := smoothstep(0.16,0.48,progress)
	var retract := smoothstep(0.47,0.96,progress)
	var reach := sin(PI*cut)
	grip.position = Vector3(0.38-0.07*draw-0.35*cut+0.22*retract,
		-0.72+0.64*draw-0.094*cut-0.57*retract,-0.35-0.18*reach)
	grip.rotation = Vector3(-0.23-0.13*reach,0.22-0.5*cut,0.18+1.19*cut)
	# Keep the wrist attached while the forearm pivots toward the shoulder.
	sleeve.position = grip.transform*Vector3(0.06,-0.033,0)
	sleeve.basis = Basis.looking_at(sleeve.position-Vector3(0.36,-0.39,0.08))

const VIOLET := Color("ad51ff")
const WEAVE := Color("394750")
var bracer := Node3D.new()

func glove(pos: Vector3, dims: Vector3, tint: Color, tilt:=0.0):
	var part := MeshInstance3D.new()
	var pad := SphereMesh.new()
	pad.radial_segments = 12
	pad.rings = 6
	part.mesh = pad
	part.scale = dims
	part.rotation.z = tilt
	grip.finish(part,pos,tint,false,plasma)

var arena_sword: Node3D
var survival_parts := []

func use_arena_sword(enabled: bool):
	if enabled and not arena_sword:
		arena_sword = preload("res://art/armory/sundering.glb").instantiate()
		plasma.add_child(arena_sword)
	if arena_sword:
		arena_sword.visible = enabled
		for piece in survival_parts:
			piece.visible = not enabled

func build_sword():
	add_child(plasma)
	add_child(bracer)
	plasma.add_child(preload("res://art/armory/sabre.glb").instantiate())
	survival_parts = plasma.get_children()
	# Padded palm, curled finger segments and overlapping thumb.
	glove(Vector3(0.032,0,-0.019),Vector3(0.103,0.133,0.106),WEAVE)
	for i in 4:
		var at := Vector3(-0.009,0.043-0.029*i,0.031)
		glove(at,Vector3(0.113-i*0.006,0.039,0.055),Armory.BLACK,-0.08)
		glove(at+Vector3(-0.035,0,-0.028),Vector3(0.045,0.036,0.076),WEAVE)
		glove(at+Vector3(-0.018,0,0.022),Vector3(0.047,0.026,0.014),WEAVE)
	glove(Vector3(0.039,0.015,0.052),Vector3(0.05,0.109,0.054),WEAVE,0.66)
	glove(Vector3(0.002,0.044,0.055),Vector3(0.042,0.067,0.045),Armory.BLACK,1.14)
	grip.barrel(Vector3(0,0,0.175),0.074,0.33,WEAVE,false,bracer)
	grip.barrel(Vector3(0,0,0.021),0.06,0.078,Armory.BLACK,false,bracer)
	for z in [0.057,0.074,0.159]:
		grip.barrel(Vector3(0,0,z),0.077,0.012,Armory.BLACK,false,bracer)
	grip.shell(Vector3(0,0.065,0.116),0.094,0.039,0.087,0.013,Armory.GRAPHITE,bracer)
	grip.box(Vector3(0,0.086,0.103),Vector3(0.072,0.005,0.012),Armory.COPPER,false,bracer)
	var spill := OmniLight3D.new()
	spill.light_color = VIOLET
	spill.light_energy = 1.4
	spill.omni_range = 1.8
	spill.position = Vector3(0,0.44,0)
	plasma.add_child(spill)

func sword_pose(progress: float):
	# Follow the shoulder arc through contact at 32% of the swing, then
	# recover below the line of sight instead of replaying the cut backwards.
	var windup := smoothstep(0,0.155,progress)
	var cut := smoothstep(0.155,0.495,progress)
	var recover := smoothstep(0.51,1,progress)
	var bank := sin(PI*recover)
	var reach := sin(PI*cut)
	var yaw := -0.16+0.78*windup-2.04*cut+1.26*recover
	var pitch := 0.88-0.07*windup-0.99*cut+1.06*recover-0.64*bank
	var right := Vector3(cos(yaw),0,sin(yaw))
	var blade := Vector3(sin(yaw)*cos(pitch),sin(pitch),-cos(yaw)*cos(pitch))
	plasma.basis = Basis(right,blade,right.cross(blade)).rotated(blade,0.32-0.86*cut+0.54*recover)
	plasma.position = Vector3(0.296,-0.246,-0.441)+Vector3(0.104,0.102,0.05)*windup
	plasma.position += Vector3(-0.526,-0.064,-0.04)*cut+Vector3(0.422,-0.038,-0.01)*recover
	plasma.position += Vector3(0,0.04,-0.154)*reach+Vector3(0,-0.161,-0.05)*bank
	bracer.position = plasma.transform*Vector3(0.053,-0.037,0.007)
	var elbow := Vector3(0.39-0.12*(cut-recover),-0.428,0.014)
	var forearm := elbow-bracer.position
	bracer.basis = Basis.looking_at(-forearm).scaled_local(Vector3(1,1,forearm.length()/0.33))
