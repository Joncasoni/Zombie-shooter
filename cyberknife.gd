extends Node3D

const Armory = preload("res://armory.gd")
const CYAN := Color("00cfe8")
const CORE := Color("a3ffff")
const GLOVE := Color("242937")
var grip := Armory.new()
var sleeve := Node3D.new()
var plasma := Node3D.new()

# Manufacture the blade from asymmetric plates. Coordinates are in millimetres.
func plate(outline: PackedVector2Array, thickness: float, tint: Color, hot := false, mount: Node3D=grip):
	var faces := Geometry2D.triangulate_polygon(outline)
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	st.set_smooth_group(-1)
	for side in [-1,1]:
		for i in range(0,faces.size(),3):
			for corner in [0,2,1] if side>0 else [0,1,2]:
				var p := outline[faces[i+corner]]
				st.add_vertex(Vector3(p.x,p.y,side*thickness)*0.001)
	for i in outline.size():
		var u := Vector3(outline[i].x,outline[i].y,thickness)*0.001
		var v := Vector3(outline[i-1].x,outline[i-1].y,thickness)*0.001
		var back := Vector3.FORWARD*thickness*0.002
		for pt in [u,u+back,v,v,u+back,v+back]:
			st.add_vertex(pt)
	st.generate_normals()
	var piece := MeshInstance3D.new()
	piece.mesh = st.commit()
	grip.finish(piece,Vector3.ZERO,tint,hot,mount)
	piece.material_override.cull_mode = BaseMaterial3D.CULL_DISABLED

func build():
	add_child(grip)
	grip.add_child(grip.slider)
	add_child(sleeve)
	plate([Vector2(-24,69),Vector2(24,69),Vector2(24,211),Vector2(17,232),
		Vector2(17,254),Vector2(-21,317),Vector2(-32,212)],6,Armory.EDGE)
	plate([Vector2(-33,87),Vector2(-22,88),Vector2(-25,211),Vector2(-21,317),
		Vector2(-40,217)],4,CYAN,true)
	plate([Vector2(-33,87),Vector2(-30,88),Vector2(-36,217),Vector2(-21,317),
		Vector2(-40,217)],4.6,CORE,true)
	plate([Vector2(-13,71),Vector2(18,71),Vector2(18,208),Vector2(-17,290),
		Vector2(-20,211)],7,Armory.GRAPHITE)
	plate([Vector2(-9,105),Vector2(1,105),Vector2(1,212),Vector2(-12,244)],7.8,CYAN,true)
	for i in 4:
		grip.box(Vector3(0.014,0.13+i*0.018,0.007),Vector3(0.015,0.007,0.005),Armory.BLACK).rotation.z = 0.42
	grip.shell(Vector3.ZERO,0.044,0.19,0.046,0.009,Armory.BLACK)
	grip.shell(Vector3(0,0.078,0),0.133,0.026,0.052,0.009,Armory.GRAPHITE)
	grip.shell(Vector3(0,0.098,0),0.072,0.033,0.034,0.009,Armory.CERAMIC)
	grip.barrel(Vector3(0,0.083,0.023),0.022,0.014,Armory.BLACK)
	grip.barrel(Vector3(0,0.083,0.031),0.014,0.005,CYAN,true)
	grip.barrel(Vector3(0,0.083,0.035),0.008,0.004,Armory.GRAPHITE)
	grip.shell(Vector3(0,-0.092,0),0.062,0.023,0.057,0.006,Armory.EDGE)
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
const ARC := Color("fceaff")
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
	# A swept edge with a hot filament running past the split emitter.
	plate([Vector2(-48,125),Vector2(-47,565),Vector2(-31,764),Vector2(49,944),
		Vector2(32,712),Vector2(32,125)],7,VIOLET,true,plasma)
	plate([Vector2(-43,127),Vector2(-42,567),Vector2(-26,761),Vector2(49,944),
		Vector2(2,729),Vector2(-12,555),Vector2(-13,127)],8,ARC,true,plasma)
	plate([Vector2(-6,142),Vector2(-4,542),Vector2(18,738),Vector2(46,897),
		Vector2(29,708),Vector2(29,142)],9,Color("471a83"),true,plasma)
	plate([Vector2(3,151),Vector2(6,539),Vector2(25,699),Vector2(17,544),
		Vector2(17,151)],10,VIOLET,true,plasma)
	plate([Vector2(-14,102),Vector2(-11,333),Vector2(14,418),Vector2(28,172),
		Vector2(30,100)],12,Armory.BLACK,false,plasma)
	plate([Vector2(-10,138),Vector2(-5,317),Vector2(12,381),Vector2(18,136)],13,Armory.STEEL,false,plasma)
	for i in 6:
		grip.box(Vector3(0.004,0.19+i*0.022,0.014),Vector3(0.016,0.007,0.003),ARC,true,plasma).rotation.z = 0.47
	grip.barrel(Vector3(0,-0.02,0),0.028,0.247,Armory.BLACK,false,plasma).rotation.x = 0
	for y in [-0.136,-0.117,-0.098,0.069,0.112,0.135]:
		grip.barrel(Vector3(0,y,0),0.036,0.014,Armory.COPPER if y==0.112 else Armory.GRAPHITE,false,plasma).rotation.x = 0
	grip.shell(Vector3(0,0.091,0),0.194,0.046,0.073,0.015,Armory.BLACK,plasma)
	for side in [-1,1]:
		var jaw := Vector3(side*0.06,0.134,0)
		grip.shell(jaw,0.032,0.131,0.053,0.009,Armory.STEEL,plasma).rotation.z = side*0.25
		grip.shell(jaw+Vector3.BACK*0.027,0.021,0.105,0.006,0.005,Armory.BLACK,plasma).rotation.z = side*0.25
		grip.box(jaw+Vector3.BACK*0.031,Vector3(0.006,0.074,0.003),VIOLET,true,plasma).rotation.z = side*0.25
	for ring in [[0.034,Armory.GRAPHITE],[0.027,Armory.COPPER],[0.023,Armory.INK],[0.017,VIOLET],[0.009,ARC]]:
		grip.barrel(Vector3(0,0.094,0.062-ring[0]),ring[0],0.021,ring[1],ring[0]<0.02,plasma)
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
