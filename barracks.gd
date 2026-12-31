extends RefCounted

# The collision hulls of the bunks and cargo cases are supplied by the station.
# Work in local sections facing +Z, then bake all hard and soft kit by finish.
const RAIL := Color("455362")
const DARK := Color("151e26")
const ASH := Color("151215")
const FABRIC := Color("667875")
const LINEN := Color("c6bfb0")
const OCHRE := Color("c3783e")
const LIGHT := Color("90e6f7")
var section := Transform3D.IDENTITY
var finishes := {}
var cube := BoxMesh.new()
var oval := SphereMesh.new()

func piece(at: Vector3, size: Vector3, color: Color, angle:=0.0, soft:=false):
	if not finishes.has(color):
		var shape := SurfaceTool.new()
		shape.begin(Mesh.PRIMITIVE_TRIANGLES)
		finishes[color] = shape
	var basis := Basis(Vector3.BACK,angle)*Basis.from_scale(size)
	finishes[color].append_from(oval if soft else cube,0,section*Transform3D(basis,at))

func stencil(room: Node3D, title: String, at: Vector3, scale: float):
	var text: Label3D = room.sign_at(title,section*at,LINEN,section.basis.get_euler().y)
	text.pixel_size = scale
	text.outline_size = 0
	text.visibility_range_end = 18.0
	text.shaded = true

func build(room: Node3D):
	oval.radial_segments = 12
	oval.rings = 6
	for row in 2:
		var z := -4.0 if row==0 else 4.0
		for column in 2:
			var index := row*2+column
			var center := Vector3(-26+column*8,0,z)
			section = Transform3D(Basis(Vector3.UP,PI*row),center)
			bunks(room,index)
			for side in [-1.0,1.0]:
				section = Transform3D(Basis(Vector3.UP,side*PI/2),center)
				locker(room,index)
		# Personal effects on two existing low cases in the centre aisle.
		section = Transform3D(Basis(Vector3.UP,PI/2),Vector3(-22,1.34,z*0.45))
		if row==0:
			helmet(Vector3(0.29,0,-0.42))
		else:
			piece(Vector3(-0.23,0.06,0.1),Vector3(0.57,0.12,0.4),DARK)
			piece(Vector3(-0.23,0.124,0.1),Vector3(0.51,0.014,0.34),FABRIC)
			for w in [0.24,0.055]:
				piece(Vector3(-0.23,0.134,0.1),Vector3(w,0.014,0.295-w),LINEN)
		for i in 3:
			piece(Vector3(0.33-i*0.041,0.005*i+0.007,0.34+i*0.16),Vector3(0.23,0.005,0.28),LINEN)
	bake(room)

func bunks(room: Node3D, index: int):
	# The original warm strips remain just above each pillow.
	for level in 2:
		var y := 0.57+1.25*level
		var slept := (index+level)%3==0
		piece(Vector3(0,y,0.98),Vector3(3.35,0.13,0.23),LINEN)
		piece(Vector3(-1.24,y+0.14,0.99),Vector3(0.74,0.22,0.28),LINEN,-0.09,true)
		var blanket := FABRIC if index%2==0 else RAIL
		var offset := 0.33 if slept else 0.68
		piece(Vector3(offset,y+0.064,1.014),Vector3(1.73,0.18,0.25),blanket)
		for seam in [-0.7,-0.64,0.67]:
			piece(Vector3(offset+seam,y+0.064,1.144),Vector3(0.038,0.18,0.016),LINEN)
		if slept:
			piece(Vector3(0.19,y-0.08,1.15),Vector3(0.92,0.39,0.069),blanket,0.12)
			for i in 5:
				piece(Vector3(-0.18+i*0.175,y-0.053,1.183),Vector3(0.099,0.36,0.05),blanket,0.05*i,true)
		else:
			piece(Vector3(1.26,y+0.227,0.99),Vector3(0.46,0.21,0.29),OCHRE,0,true)
		piece(Vector3(0,y-0.203,1.04),Vector3(3.52,0.075,0.09),RAIL)
		for x in [-1.6,-0.9]:
			piece(Vector3(x,y+0.12,1.12),Vector3(0.052,0.45,0.055),RAIL)
		piece(Vector3(-1.25,y+0.335,1.12),Vector3(0.75,0.06,0.06),RAIL)
	# Ladder and numbered headboard.
	for x in [1.29,1.75]:
		piece(Vector3(x,1.34,1.16),Vector3(0.058,2.58,0.066),DARK)
	for i in 7:
		piece(Vector3(1.52,0.28+i*0.363,1.16),Vector3(0.45,0.05,0.075),RAIL)
	piece(Vector3(-1.16,2.66,0.875),Vector3(1.45,0.23,0.07),DARK)
	stencil(room,"R09    /    BERTH    0%d"%(index+1),Vector3(-1.16,2.66,0.919),0.00182)

func locker(room: Node3D, index: int):
	piece(Vector3(0,1.42,2.022),Vector3(1.49,2.6,0.065),DARK)
	piece(Vector3(0,1.42,2.064),Vector3(1.35,2.44,0.046),RAIL)
	piece(Vector3(-0.53,1.42,2.095),Vector3(0.098,2.42,0.025),OCHRE)
	for i in 5:
		piece(Vector3(0.064,0.37+i*0.067,2.103),Vector3(0.83,0.038,0.052),DARK)
	stencil(room,"G  /  0%d"%(index+1),Vector3(0.053,2.36,2.108),0.0045)
	if index==3:
		# Pried-off inspection hatch with torn insulation and snapped copper.
		piece(Vector3(0.08,1.57,2.106),Vector3(0.91,0.95,0.052),ASH)
		for i in 5:
			piece(Vector3(-0.23+i*0.13,1.75-0.02*i,2.15),Vector3(0.045,0.45+0.06*i,0.056),OCHRE if i%2==0 else RAIL,0.055*i)
		piece(Vector3(0.03,1.074,2.179),Vector3(0.95,0.49,0.055),RAIL,-0.31)
		for i in 3:
			piece(Vector3(-0.37+i*0.26,1.304,2.217),Vector3(0.065,1.25,0.015),ASH,-0.48)
		return
	# Field pack with webbing, latches, rolled bed mat and two pockets.
	piece(Vector3(0,1.71,2.15),Vector3(0.19,0.36,0.051),DARK)
	piece(Vector3(0,1.36,2.184),Vector3(0.65,0.79,0.21),FABRIC)
	piece(Vector3(0,1.78,2.22),Vector3(0.91,0.26,0.27),FABRIC,0,true)
	for side in [-1.0,1.0]:
		piece(Vector3(0.179*side,1.22,2.306),Vector3(0.265,0.32,0.094),FABRIC)
		piece(Vector3(0.179*side,1.445,2.359),Vector3(0.06,0.89,0.03),DARK)
		piece(Vector3(0.179*side,1.34,2.383),Vector3(0.09,0.083,0.022),OCHRE)
	piece(Vector3(0,1.591,2.31),Vector3(0.55,0.143,0.045),DARK)
	piece(Vector3(0,1.594,2.34),Vector3(0.129,0.029,0.012),LIGHT)

func helmet(at: Vector3):
	piece(at+Vector3.UP*0.159,Vector3(0.412,0.38,0.408),RAIL,0,true)
	piece(at+Vector3(0,0.177,0.104),Vector3(0.399,0.174,0.32),DARK,0,true)
	piece(at+Vector3(0,0.177,0.26),Vector3(0.133,0.014,0.014),LIGHT)
	piece(at+Vector3(0,0.061,0.172),Vector3(0.187,0.099,0.116),DARK)

func bake(room: Node3D):
	for tint in finishes:
		var mesh := MeshInstance3D.new()
		mesh.mesh = finishes[tint].commit()
		var mat := StandardMaterial3D.new()
		mat.albedo_color = tint
		mat.roughness = 0.89 if tint in [FABRIC,LINEN] else 0.54
		if tint==LIGHT:
			mat.emission_enabled = true
			mat.emission = tint
		else:
			mat.albedo_texture = preload("res://art/cast.webp")
			mat.uv1_triplanar = true
			mat.uv1_world_triplanar = true
			mat.uv1_scale = Vector3.ONE*3
		mesh.material_override = mat
		room.add_child(mesh)
