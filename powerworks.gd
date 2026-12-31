extends RefCounted

# The four existing steel columns remain the collision and navigation boundaries.
const IRON := Color("34424c")
const SEAM := Color("111920")
const BUS := Color("96adb7")
const EDGE := Color("95acb6")
const COPPER := Color("c06a3b")
const SAFETY := Color("ed973a")
const PILOT := Color("ff7133")
const LIVE := Color("61f9e4")
var parts := {}

func panel(at: Vector3,size: Vector3,tint: Color,basis:=Basis.IDENTITY):
	if not parts.has(tint):
		parts[tint] = []
	parts[tint].append(Transform3D(basis.scaled_local(size),at))

func link(a: Vector3,b: Vector3,width: float,tint: Color):
	var line := b-a
	panel((a+b)/2,Vector3(width,line.length()+0.012,width),tint,Basis(Quaternion(Vector3.UP,line.normalized())))

# An axial alternator fills the otherwise blank bulkhead over the breaker.
func stator():
	var hub := Vector3(0,5.03,21.55)
	panel(hub,Vector3(5.6,5.12,0.21),SEAM)
	for k in 32:
		var angle := TAU*k/32.0
		var frame := Basis(Vector3.BACK,angle)
		var radial := frame.y
		for r in [0.61,1.41,2.17]:
			panel(hub+radial*r+Vector3.FORWARD*0.19,Vector3(r*0.202,0.14,0.31),IRON,frame)
			panel(hub+radial*r+Vector3.FORWARD*0.36,Vector3(r*0.186,0.052,0.048),EDGE,frame)
		# Swept vanes, with a separate illuminated core when the breaker closes.
		panel(hub+radial*0.98+Vector3.FORWARD*0.15,Vector3(0.115,0.78,0.078),EDGE,frame.rotated(Vector3.BACK,0.38))
		panel(hub+radial*1.78+Vector3.FORWARD*0.23,Vector3(0.302,0.53,0.33),COPPER,frame)
		for j in 3:
			panel(hub+radial*(1.58+j*0.18)+Vector3.FORWARD*0.405,Vector3(0.292,0.041,0.041),SEAM,frame)
		if k%4==0:
			panel(hub+radial*1.83+Vector3.FORWARD*0.44,Vector3(0.24,1.09,0.25),IRON,frame)
			panel(hub+radial*1.83+Vector3.FORWARD*0.58,Vector3(0.085,0.51,0.035),PILOT,frame)
		else:
			panel(hub+radial*1.28+Vector3.FORWARD*0.38,Vector3(0.223,0.057,0.033),LIVE,frame)
		panel(hub+radial*0.43+Vector3.FORWARD*0.39,Vector3(0.091,0.113,0.047),LIVE,frame)
	for i in 3:
		panel(hub+Vector3.FORWARD*(0.29+i*0.05),Vector3(0.46,0.46,0.047),IRON,Basis(Vector3.BACK,i*PI/6))
	panel(hub+Vector3.FORWARD*0.445,Vector3(0.2,0.2,0.045),LIVE,Basis(Vector3.BACK,PI/4))

func transformer(base: Vector3):
	for k in 6:
		var c := base+Vector3.UP*(0.85+k*1.1)
		# Leave the amber indicator in the gap between the two clamp flanges.
		for s in [-1,1]:
			panel(c+Vector3.UP*0.139*s,Vector3(2.174,0.132,2.174),IRON)
			panel(c+Vector3.UP*0.202*s,Vector3(2.181,0.024,2.181),EDGE)
		for j in 5:
			panel(c+Vector3.UP*(0.29+j*0.119),Vector3(2.078,0.087,2.078),COPPER)
	for x in [-1.0,1.0]:
		for z in [-1.0,1.0]:
			var post := base+Vector3(x*0.98,4,z*0.98)
			panel(post,Vector3(0.316,7.98,0.316),SEAM)
			panel(post+Vector3(x*0.089,0,z*0.089),Vector3(0.181,7.91,0.181),IRON)
			panel(post+Vector3(x*0.176,0,z*0.176),Vector3(0.029,6.83,0.029),LIVE)
			for y in [0.43,3.61,6.89]:
				panel(post+Vector3.UP*(y-4),Vector3(0.416,0.165,0.416),SAFETY)
	panel(base+Vector3.UP*0.28,Vector3(2.31,0.56,2.31),IRON)
	panel(base+Vector3.UP*7.44,Vector3(2.31,1.1,2.31),IRON)
	# Diagonal keep-clear bands painted flat on the deck.
	for face in 4:
		var turn := Basis(Vector3.UP,face*PI/2)
		var line := base+turn.z*1.35
		panel(line+Vector3.UP*0.012,Vector3(2.71,0.01,0.3),SEAM,turn)
		for i in 9:
			panel(line+turn.x*(i-4)*0.296+Vector3.UP*0.021,Vector3(0.124,0.006,0.307),SAFETY,turn.rotated(Vector3.UP,0.47))

func build(room) -> Node3D:
	stator()
	for side in [-1.0,1.0]:
		var x: float = side*6.5
		transformer(Vector3(x,0,12.36))
		transformer(Vector3(x,0,15.64))
		# Three bus bars climb above the air returns, then turn into the alternator.
		for j in 3:
			var origin := Vector3(x+side*(0.42*j-0.42),6.48,16.69)
			link(origin,origin+Vector3.BACK*3.82,0.282,IRON)
			var bend := Vector3(x,5.77-j*0.43,21.23)
			link(origin+Vector3.BACK*3.82,bend,0.272,IRON)
			link(bend,Vector3(side*2.23,bend.y,bend.z),0.268,BUS)
			for k in 5:
				panel(Vector3(side*(2.74+k*0.79),bend.y,bend.z),Vector3(0.138,0.358,0.358),COPPER)
		for j in 3:
			panel(Vector3(x,6.48,17.54+j*1.29),Vector3(1.48,0.47,0.11),SAFETY)
		panel(Vector3(side*1.75,1.62,21.51),Vector3(0.184,3.24,0.276),IRON)
		panel(Vector3(side*1.75,1.64,21.36),Vector3(0.046,2.73,0.038),PILOT)
		for k in 5:
			var z := 8.41+k*2.51
			for half in [-1,1]:
				link(Vector3(side*1.89,0.019,z+0.08*half),Vector3(side*1.71,0.019,z+0.08*half+0.17),0.027,SAFETY)
		var cabinet := Vector3(side*3.98,1.54,21.67)
		panel(cabinet,Vector3(1.85,3.08,0.298),IRON)
		panel(cabinet+Vector3.FORWARD*0.174,Vector3(1.59,2.6,0.088),SEAM)
		for k in 7:
			var relay := cabinet+Vector3(0,0.68-k*0.301,-0.238)
			if side>0 and k in [2,3]:
				continue
			panel(relay,Vector3(1.51,0.268,0.09),EDGE)
			panel(relay+Vector3(0.56,0,-0.062),Vector3(0.19,0.049,0.034),LIVE)
		room.sign_at("A  /  LOAD" if side<0 else "B  /  FAULT",cabinet+Vector3(0,1.056,-0.249),EDGE if side<0 else PILOT,PI).pixel_size = 0.002
	# Torn leads hang from the two missing contactors in cabinet B.
	for i in 4:
		var p := Vector3(3.56+i*0.154,1.72,21.44)
		var end := p+Vector3(-0.18+0.072*i,-0.51-0.084*i,-0.158)
		link(p,end,0.052,SEAM)
		link(end,end+Vector3(0.035,-0.104,-0.05),0.032,COPPER)
	var active := Node3D.new()
	room.add_child(active)
	for color in parts:
		var material := StandardMaterial3D.new()
		material.albedo_color = color
		if color in [LIVE,PILOT]:
			material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		else:
			material.metallic = 0.48
			material.roughness = 0.41
			material.albedo_texture = preload("res://art/hull.webp")
			material.uv1_triplanar = true
			material.uv1_world_triplanar = true
			material.uv1_scale = Vector3.ONE*0.57
		if color==BUS:
			material.next_pass = room.lighting.current
		var batch := MultiMesh.new()
		batch.transform_format = MultiMesh.TRANSFORM_3D
		batch.mesh = BoxMesh.new()
		batch.mesh.material = material
		batch.instance_count = parts[color].size()
		for i in batch.instance_count:
			batch.set_instance_transform(i,parts[color][i])
		var node := MultiMeshInstance3D.new()
		node.multimesh = batch
		node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		if color==LIVE:
			active.add_child(node)
		else:
			room.add_child(node)
	var glow := OmniLight3D.new()
	glow.position = Vector3(0,5,19.92)
	glow.light_color = LIVE
	glow.light_energy = 3.2
	glow.omni_range = 4.5
	active.add_child(glow)
	return active
