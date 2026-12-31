extends RefCounted

# Each room has its own static batches so the walls can cull the other wing.
const DARK := Color("1e2c38")
const RIM := Color("879aa8")
const PAINT := Color("d06929")
const MINT := Color("50ffb1")
const ICE := Color("77c4ff")
const WARN := Color("ff6c29")
const GRID := Color("43abaf")
var sets := {}

func panel(pos: Vector3,size: Vector3,color: Color,axes:=Basis.IDENTITY):
	if not sets.has(color):
		sets[color] = []
	sets[color].append(Transform3D(axes.scaled_local(size),pos))

func rod(a: Vector3,b: Vector3,r: float,color: Color):
	var delta := b-a
	panel((a+b)/2,Vector3(r,delta.length()+r*0.2,r),color,Basis(Quaternion(Vector3.UP,delta.normalized())))

func ring(center: Vector3,r: float,rotation: Basis,width: float,color: Color,n:=40):
	for i in n:
		var a := TAU*(i+0.5)/n
		var axes := rotation*Basis(Vector3.BACK,a)
		panel(center+axes.x*r,Vector3(width,TAU*r/n+0.004,width),color,axes)

func bake(parent: Node3D):
	for color in sets:
		var mat := StandardMaterial3D.new()
		mat.albedo_color = color
		if color in [MINT,ICE,WARN,GRID]:
			mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
			mat.emission_enabled = true
			mat.emission = color
			mat.emission_energy_multiplier = 0.6
		else:
			mat.albedo_texture = preload("res://art/cast.webp")
			mat.uv1_triplanar = true
			mat.uv1_world_triplanar = true
			mat.metallic = 0.46
			mat.roughness = 0.42
		var batch := MultiMesh.new()
		batch.transform_format = MultiMesh.TRANSFORM_3D
		batch.mesh = BoxMesh.new()
		batch.mesh.material = mat
		batch.instance_count = sets[color].size()
		for i in batch.instance_count:
			batch.set_instance_transform(i,sets[color][i])
		var node := MultiMeshInstance3D.new()
		node.multimesh = batch
		node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		parent.add_child(node)
	sets.clear()

func build(room):
	radar(room)
	bake(room)
	radio(room)
	bake(room)

func radar(room):
	# The middle cargo plinth supports a projected orbital map. The tilted
	# satellite track is a child of the same simulation clock as the radar.
	var center := Vector3(22,2.75,0)
	# Translucent scan lines separate the projection from the bright vista.
	var projection := MeshInstance3D.new()
	var globe := SphereMesh.new()
	globe.radius = 0.773
	globe.height = 1.546
	projection.mesh = globe
	projection.position = center
	projection.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var projected := ShaderMaterial.new()
	projected.shader = preload("res://orbit.gdshader")
	projection.material_override = projected
	room.add_child(projection)
	var flat := Basis(Vector3.RIGHT,PI/2)
	var tilt := Basis(Vector3.FORWARD,0.36)*Basis(Vector3.RIGHT,1.12)
	var mount := Node3D.new()
	room.add_child(mount)
	mount.position = center
	mount.basis = tilt
	var beacon := Node3D.new()
	mount.add_child(beacon)
	room.scopes.append(beacon)
	panel(Vector3(1.18,0,0),Vector3(0.09,0.09,0.09),WARN)
	for i in 8:
		var axes := Basis(Vector3.BACK,i*0.046)
		panel(axes.x*1.18,Vector3(0.032-i*0.003,0.043,0.019),WARN,axes)
	bake(beacon)
	ring(center,1.18,tilt,0.019,GRID,56)
	for i in 5:
		ring(center,0.78,Basis(Vector3.UP,i*PI/5.0),0.016,GRID)
	for i in range(-3,4):
		var h := i*0.21
		ring(center+Vector3.UP*h,sqrt(0.78*0.78-h*h),flat,0.016,MINT if i==0 else GRID)
	# Broken contact chain approaching the equator.
	for i in 6:
		var angle := 0.34*i
		var pos := center+Vector3(-cos(angle)*0.79,0.21-i*0.056,sin(angle)*0.79)
		panel(pos,Vector3.ONE*0.052,WARN if i<3 else MINT)
	for y in [1.42,4.44]:
		var dir := 1.0 if y<2.0 else -1.0
		var pos := Vector3(22,y,0)
		panel(pos,Vector3(2.28,0.12,1.52),DARK)
		for i in 3:
			ring(pos+Vector3.UP*dir*0.096,0.34+i*0.14,flat,0.043 if i!=1 else 0.105,MINT if i==0 else RIM)
		for side in [-1,1]:
			panel(pos+Vector3(side*0.93,dir*0.083,0),Vector3(0.2,0.09,1.37),RIM)
			for i in 6:
				panel(pos+Vector3(side*0.93,dir*0.135,i*0.2-0.5),Vector3(0.14,0.018,0.077),MINT if i<3 else DARK)
	var spill := OmniLight3D.new()
	spill.position = center
	spill.light_color = MINT
	spill.light_energy = 2.4
	spill.omni_range = 4.1
	room.add_child(spill)
	# Ceiling receiver anchored between the overhead rails.
	for side in [-1,1]:
		for z in [-0.58,0.58]:
			rod(Vector3(22+side,4.45,z),Vector3(22+side*2.4,7.37,z),0.12,RIM)
			rod(Vector3(22+side*0.82,4.45,z),Vector3(22+side*0.82,7.37,z),0.09,DARK)
	for i in 6:
		var pos := Vector3(22,4.65+i*0.38,0)
		ring(pos,0.79,flat,0.21,DARK,16)
		ring(pos+Vector3.UP*0.14,0.81,flat,0.061,MINT if i==0 else PAINT,24)
	room.sign_at("ORBIT  /  09      •      03 CONTACTS",Vector3(20.85,4.456,0),MINT,-PI/2).pixel_size = 0.00137
	# Articulated observation port supports and recessed service channels.
	for i in range(-2,3):
		var z := 3.5*i
		panel(Vector3(31.55,4.04,z),Vector3(0.29,7.85,0.22),DARK)
		for y in [1.42,6.7]:
			panel(Vector3(31.52,y,z),Vector3(0.42,0.34,0.41),RIM)
			panel(Vector3(31.28,y,z),Vector3(0.055,0.093,0.28),MINT)
			for side in [-1,1]:
				if absf(z+side*0.8)<7.6:
					rod(Vector3(31.52,y,z+side*0.8),Vector3(31.52,y+signf(4-y)*0.82,z),0.115,DARK)
	for z in [-5.25,-1.75,1.75,5.25]:
		panel(Vector3(31.68,0.58,z),Vector3(0.21,1.12,3.22),RIM)
		for i in 13:
			panel(Vector3(31.56,0.68,z+i*0.207-1.24),Vector3(0.086,0.51,0.128),DARK)

func radio(room):
	# Server fronts on the lower deck and receiver traces on the mezzanine.
	for side in [-1,1]:
		for i in 4:
			var x: float = side*(2.5+i*0.98)
			panel(Vector3(x,1.53,-18.24),Vector3(0.87,2.81,0.072),DARK)
			for j in 7:
				var y := 0.45+j*0.35
				panel(Vector3(x,y,-18.18),Vector3(0.775,0.244,0.085),RIM)
				panel(Vector3(x,y,-18.128),Vector3(0.62,0.14,0.026),DARK)
				var lost: bool = side>0 and i==2
				panel(Vector3(x-0.265,y,-18.106),Vector3(0.032,0.061,0.022),WARN if lost else ICE)
				for k in 6:
					if (i+3*j+k*7)%9<5:
						panel(Vector3(x+0.029+k*0.045,y,-18.106),Vector3(0.018,0.042,0.022),PAINT if lost else ICE)
			rod(Vector3(x,2.88,-18.35),Vector3(x,3.69,-18.54),0.105,DARK)
		var sx: float = side*5.94
		panel(Vector3(sx,4.53,-15.876),Vector3(5.23,0.86,0.078),DARK)
		for i in 63:
			var x: float = sx+(i-31)*0.075
			var height := 0.032+absf(sin(i*1.7)*cos(i*0.33))*0.49
			var fail: bool = side>0 and i>26
			panel(Vector3(x,4.52,-15.818),Vector3(0.032,0.033 if fail else height,0.022),WARN if fail else ICE)
		for i in 5:
			var x: float = side*(1.95+i*1.34)
			panel(Vector3(x,3.51,-16.0),Vector3(0.18,0.61,0.27),RIM)
			rod(Vector3(x,3.55,-16.1),Vector3(x,3.19,-16.84),0.12,DARK)
		for y in [0.27,2.97,3.18]:
			panel(Vector3(side*8.82,y,-12.48),Vector3(0.14,0.122,6.97),RIM)
		# Relay housings line the high walls above the stairwells.
		for k in 5:
			var z := -10.25-k*1.06
			panel(Vector3(side*8.83,4.16,z),Vector3(0.18,1.39,0.96),DARK)
			for i in 7:
				panel(Vector3(side*8.71,3.65+i*0.171,z),Vector3(0.089,0.085,0.73),RIM)
			panel(Vector3(side*8.64,4.13,z),Vector3(0.044,0.86,0.079),ICE if k<4 else WARN)
		room.sign_at("UPLINK A    /    LIVE" if side<0 else "UPLINK B    /    SIGNAL LOST",Vector3(sx,3.81,-15.82),ICE if side<0 else WARN).pixel_size = 0.0021
		for x in [2.3,3.52,8.25]:
			panel(Vector3(x*side,5.91,-21.69),Vector3(0.26,3.79,0.22),RIM)
			panel(Vector3(x*side,5.94,-21.54),Vector3(0.054,2.24,0.052),ICE)
		for i in 7:
			var dz := -9.18-i*0.89
			var y := 0.51+i*0.595
			panel(Vector3(side*11.76,y,dz),Vector3(0.087,0.116,0.48),ICE)
