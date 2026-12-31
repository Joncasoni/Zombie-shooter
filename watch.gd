extends RefCounted

# Non-colliding Watch Floor fittings. Batch repeated pieces by finish.
const FRAME := Color("27353e")
const LIP := Color("71818a")
const CABLE := Color("10141b")
const PAINT := Color("c26d2d")
const STRIP := Color("83e4e8")
const BEACON := Color("ff742b")
var batches := {}

func panel(center: Vector3, dims: Vector3, tint: Color, angle:=0.0):
	if not batches.has(tint):
		batches[tint] = []
	var basis := Basis(Vector3.BACK,angle)*Basis.from_scale(dims)
	batches[tint].append(Transform3D(basis,center))

func rod(a: Vector3,b: Vector3,r: float,tint: Color):
	var delta := b-a
	panel((a+b)/2,Vector3(delta.length()+0.012,r,r),tint,atan2(delta.y,delta.x))

func build(room: Node3D):
	sunset(room)
	damage(room)
	# Localized ambient occlusion around the wide bases of equipment racks.
	var falloff := GradientTexture2D.new()
	falloff.gradient = Gradient.new()
	falloff.gradient.colors = PackedColorArray([Color(0.005,0.007,0.009,0.98),Color(0,0,0,0)])
	falloff.fill = GradientTexture2D.FILL_RADIAL
	falloff.fill_from = Vector2(0.5,0.5)
	falloff.fill_to = Vector2(1,0.5)
	for face in [-1.0,1.0]:
		var z: float = face*5.25
		for side in [-1.0,1.0]:
			# Structural steel returns wrap the sill and flank the pressure doors.
			var x: float = side*2.32
			panel(Vector3(x,1.94,z),Vector3(0.32,3.88,0.43),FRAME)
			panel(Vector3(x,1.73,z-face*0.23),Vector3(0.12,2.7,0.08),CABLE)
			for y in [0.36,2.86,3.3]:
				panel(Vector3(x,y,z),Vector3(0.38,0.16,0.54),LIP)
			panel(Vector3(x,1.62,z-face*0.28),Vector3(0.046,1.87,0.04),BEACON)
			for y in [0.72,2.62]:
				panel(Vector3(x,y,z-face*0.24),Vector3(0.21,0.18,0.05),PAINT)
			for xoff in [2.3,6.1]:
				var a := Vector3(side*xoff,2.99,z-0.15*face)
				var b := Vector3(side*(xoff+(0.84 if xoff<3 else -0.84)),3.85,a.z)
				rod(a,b,0.25,FRAME)
				rod(a,b,0.13,LIP)
			# Bundled signal cables in two runs suspended from the lintel.
			for n in 3:
				var prev := Vector3(side*2.5,3.91,z-0.21*face)
				for k in range(1,15):
					var t := k/14.0
					var droop: float = (0.36+0.09*n+0.11*side)*sin(t*PI)
					var next := Vector3(side*(2.5+3.65*t),3.91-droop,prev.z)
					rod(prev,next,0.043 if n else 0.07,CABLE)
					prev = next
			# Warning beacons at the air returns, clear of the red breach indicator.
			panel(Vector3(8*side,3.51,z),Vector3(1.12,0.14,0.33),FRAME)
			panel(Vector3(8*side,3.44,z-face*0.18),Vector3(0.91,0.05,0.06),BEACON)
			for k in range(5):
				var sx: float = side*(7.12+k*0.44)
				panel(Vector3(sx,3.29,z-face*0.035),Vector3(0.038,0.13,0.06),LIP)
			# Armoured mullions, reinforced service bays and paired coolant lines.
			for xx in [3.9,7.8]:
				panel(Vector3(side*xx,5.88,z),Vector3(0.19,3.54,0.48),FRAME)
				for h in [-1.0,1.0]:
					var corner := Vector3(side*xx,4.11,z)
					rod(corner+Vector3(0,0.92,0),corner+Vector3(0.83*h,0,0),0.21,FRAME)
					rod(corner+Vector3(0,0.84,0),corner+Vector3(0.77*h,0,0),0.08,PAINT)
				panel(Vector3(side*xx,4.77,z-face*0.25),Vector3(0.05,0.51,0.02),STRIP)
			for k in 3:
				var cx: float = side*(10.35+k*0.31)
				panel(Vector3(cx,3.92,z),Vector3(0.26,7.84,0.29),PAINT if k==1 else FRAME)
				for y in [0.4,1.77,3.3,5.15,6.8]:
					panel(Vector3(cx,y,z),Vector3(0.3,0.12,0.37),LIP)
			for y in [0.17,3.86]:
				panel(Vector3(side*6.98,y,z),Vector3(9.51,0.21,0.39),FRAME)
			for k in 12:
				panel(Vector3(side*(2.75+0.36*k),3.93,z-face*0.23),Vector3(0.23,0.12,0.046),CABLE)
			# Recessed service channels alongside the pedestrian lane.
			for k in 22:
				var dz: float = face*(0.12+k*0.232)
				panel(Vector3(side*2.39,0.011,dz),Vector3(0.23,0.012,0.196),CABLE)
				panel(Vector3(side*2.39,0.019,dz),Vector3(0.18,0.009,0.038),BEACON if k%9==0 else LIP)
			for k in 6:
				panel(Vector3(side*2.07,0.016,face*(0.51+k*0.91)),Vector3(0.054,0.01,0.38),PAINT)
			var contact := Sprite3D.new()
			contact.texture = falloff
			contact.pixel_size = 0.077
			contact.rotation.x = -PI/2
			contact.scale.y = 0.71
			contact.position = Vector3(side*5.5,0.008,face*2.55)
			room.add_child(contact)
			for y in [0.485,1.14]:
				panel(Vector3(side*5.5,y,face*1.69),Vector3(1.46,0.026,0.035),LIP)
			for r in [-1.0,1.0]:
				for n in 3:
					panel(Vector3(side*5.5+r*(0.59+0.075*n),0.97,face*1.69),Vector3(0.041,0.17,0.052),PAINT,-0.42)
			# Cargo corner guards and latches.
			for dx in [-0.94,0.94]:
				for dz in [-0.82,0.82]:
					var base := Vector3(side*5.5+dx,0,2.55*face+dz)
					for h in [0.17,1.17]:
						panel(base+Vector3.UP*h,Vector3(0.39,0.24,0.15),LIP)
						panel(base+Vector3.UP*h,Vector3(0.23,0.13,0.18),PAINT)
					for h in [0.42,0.88]:
						panel(base+Vector3.UP*h,Vector3(0.21,0.18,0.14),FRAME)
			for k in range(-3,4):
				panel(Vector3(side*5.5+0.21*k,1.36,face*2.55),Vector3(0.16,0.05,1.45),FRAME)
		# Window light falls across the silhouettes in the central lane.
		var glow := OmniLight3D.new()
		glow.position = Vector3(-2.85*face,4.18,face*4.28)
		glow.light_color = Color("ff935a") if face<0 else Color("6cc1eb")
		glow.omni_range = 8.2
		glow.light_energy = 4.8 if face<0 else 3.4
		glow.omni_attenuation = 1.42
		room.add_child(glow)
	# A warm rim from the sunset, confined to the length of this hall.
	var rim := SpotLight3D.new()
	rim.position = Vector3(3.3,5.28,-4.72)
	room.add_child(rim)
	rim.look_at(Vector3(-1.4,0.65,0.55))
	rim.spot_range = 12.0
	rim.spot_angle = 34
	rim.spot_attenuation = 0.75
	rim.light_color = Color("ffae6b")
	rim.light_energy = 8.0
	rim.shadow_enabled = true
	rim.shadow_bias = 0.035
	for tint in batches:
		var node := MultiMeshInstance3D.new()
		var mat := StandardMaterial3D.new()
		mat.albedo_color = tint
		mat.metallic = 0.42
		mat.roughness = 0.51
		if tint in [STRIP,BEACON]:
			mat.emission_enabled = true
			mat.emission = tint
			mat.emission_energy_multiplier = 2.2
		else:
			mat.albedo_texture = preload("res://art/cast.webp")
			mat.uv1_triplanar = true
			mat.uv1_world_triplanar = true
		var batch := MultiMesh.new()
		batch.transform_format = MultiMesh.TRANSFORM_3D
		batch.mesh = BoxMesh.new()
		batch.mesh.material = mat
		batch.instance_count = batches[tint].size()
		for i in batch.instance_count:
			batch.set_instance_transform(i,batches[tint][i])
		node.multimesh = batch
		room.add_child(node)

# Parallel shafts split by the window frame. Fade near the camera and at both ends.
func sunset(room: Node3D):
	var direction := Vector3(-4.7,-4.63,5.27).normalized()
	for spec in [Vector3(2.68,3.1,0.14),Vector3(3.34,0.37,0.095),Vector3(1.77,0.73,0.075),Vector3(4.94,1.36,0.09)]:
		var beam := MeshInstance3D.new()
		var card := QuadMesh.new()
		card.size = Vector2(spec.y,9.0)
		var mist := ShaderMaterial.new()
		mist.shader = preload("res://shaft.gdshader")
		mist.set_shader_parameter("strength", spec.z)
		card.material = mist
		beam.mesh = card
		beam.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		beam.position = Vector3(spec.x,5.9,-5.28)+direction*4.5
		beam.quaternion = Quaternion(Vector3.UP,-direction)
		beam.extra_cull_margin = 2.0
		room.add_child(beam)

func damage(room: Node3D):
	# Local impact spidering on the left pane, leaving the horizon and sun visible.
	var rng := RandomNumberGenerator.new()
	rng.seed = 1908
	var center := Vector3(-5.68,5.69,-5.55)
	var last_ring: Array[Vector3] = []
	for i in 13:
		var a := TAU*i/13.0+rng.randf_range(-0.17,0.17)
		var dir := Vector3(cos(a),sin(a),0)
		var normal := Vector3(-dir.y,dir.x,0)
		var prev := center
		var reach := rng.randf_range(0.45,1.42)
		for n in 6:
			var p := center+dir*reach*(n+1)*0.16+normal*rng.randf_range(-0.07,0.07)
			rod(prev,p,0.023-n*0.002,CABLE)
			rod(prev+Vector3.UP*0.011,p+Vector3.UP*0.011,0.01,LIP)
			if n==1:
				if last_ring and i%3!=0:
					rod(last_ring.back(),p,0.013,LIP)
				last_ring.append(p)
			if n==3:
				rod(p,p+dir*0.19+normal*0.23,0.011,LIP)
			prev = p
	# A ripped-out inspection plate and hanging wiring beneath the break.
	panel(Vector3(-5.85,3.91,-4.94),Vector3(1.36,0.29,0.13),CABLE)
	for j in 5:
		var prev := Vector3(-6.4+0.2*j,3.95,-4.8)
		for n in range(1,13):
			var t := float(n)/12
			var pt := Vector3(prev.x+0.043*sin(t*7+j),3.9-t*(0.62+0.26*j),-4.8)
			rod(prev,pt,0.045,CABLE if j!=2 else PAINT)
			prev = pt
		panel(prev,Vector3(0.056,0.088,0.057),BEACON if j==2 else LIP)
	panel(Vector3(-6.36,3.43,-4.71),Vector3(1.03,0.33,0.094),FRAME,0.69)
	for j in 6:
		panel(Vector3(-6.64+j*0.11,3.2+j*0.09,-4.65),Vector3(0.049,0.21,0.03),CABLE,0.69)
	var warning = room.sign_at("SEAL FAULT    /    01",Vector3(-5.78,4.28,-4.91),BEACON)
	warning.pixel_size = 0.0017
