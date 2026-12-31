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
	grip.add_child(plasma)
	# Emitter jaws and a longer split edge extend around the existing knife.
	for side in [-1,1]:
		grip.shell(Vector3(side*0.054,0.136,0),0.026,0.129,0.048,0.008,Armory.GRAPHITE,plasma)
		grip.box(Vector3(side*0.054,0.154,0.025),Vector3(0.011,0.071,0.003),CORE,true,plasma)
	plate([Vector2(-53,140),Vector2(-44,818),Vector2(18,975),Vector2(38,745),Vector2(47,144)],10,Color("04718d"),true,plasma)
	plate([Vector2(-53,140),Vector2(-44,818),Vector2(18,975),Vector2(-13,775),Vector2(-22,154)],11,CYAN,true,plasma)
	plate([Vector2(-52,143),Vector2(-44,818),Vector2(18,975),Vector2(-29,800),Vector2(-37,148)],12,CORE,true,plasma)
	plate([Vector2(2,153),Vector2(7,663),Vector2(18,882),Vector2(38,145)],12,Armory.INK,false,plasma)
	plate([Vector2(24,150),Vector2(15,736),Vector2(35,151)],13,CORE,true,plasma)
	for i in 8:
		grip.box(Vector3(-0.008,0.191+i*0.048,0.013),Vector3(0.013,0.006,0.003),CORE,true,plasma).rotation.z = 0.5
	var spill := OmniLight3D.new()
	spill.light_color = CYAN
	spill.light_energy = 1.6
	spill.omni_range = 2.2
	spill.position = Vector3(0,0.42,0)
	plasma.add_child(spill)
	pose(0)

func pose(progress: float, powered:=false):
	plasma.visible = powered
	var draw := smoothstep(0.0,0.19,progress)
	var cut := smoothstep(0.16,0.48,progress)
	var retract := smoothstep(0.47,0.96,progress)
	var reach := sin(PI*cut)
	grip.position = Vector3(0.38-0.07*draw-0.35*cut+0.22*retract,
		-0.72+0.64*draw-0.094*cut-0.57*retract,-0.35-0.18*reach)
	grip.rotation = Vector3(-0.23-0.13*reach,0.22-0.5*cut,0.18+1.19*cut)
	if powered:
		var sweep := smoothstep(0.12,0.52,progress)-smoothstep(0.54,1.0,progress)
		var windup := sin(PI*smoothstep(0.0,0.22,progress))
		grip.position = Vector3(0.32+0.055*windup-0.52*sweep,-0.25+0.08*reach-0.042*sweep,-0.435-0.09*reach)
		grip.rotation = Vector3(-0.74-0.40*reach,0.28-0.56*sweep,0.07-0.34*windup+1.32*sweep)
	# Keep the wrist attached while the forearm pivots toward the shoulder.
	sleeve.position = grip.transform*Vector3(0.06,-0.033,0)
	sleeve.basis = Basis.looking_at(sleeve.position-Vector3(0.36,-0.39,0.08))
