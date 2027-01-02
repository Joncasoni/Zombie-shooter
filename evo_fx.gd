extends RefCounted

const Discharge = preload("res://discharge.gd")
const TINT := [Color("5d99ff"),Color("04ffea"),Color("ff5516"),Color("ff246d"),
	Color("79f2ff"),Color("ffbe17"),Color("379eff"),Color("a635ff")]
const PROFILE := ["Vortex","Fork","Crown","Petal","Lance","Crown","Arc","Vortex"]
const SCALE := [Vector3(1,1,1.3),Vector3(1.6,1.6,1.2),Vector3(.9,.9,1.0),Vector3(1.35,1.35,1.9),
	Vector3(1.4,1.4,1.3),Vector3(1.35,1.35,1.5),Vector3(1.4,1.4,1.3),Vector3(1.6,1.6,1.6)]

# Use the discharge meshes in reverse to trail the hot core. Only one
# decorated pellet per shell, while every pellet gets the new spectrum.
static func decorate(streak: Node3D, gun: int, main: bool):
	if not main:
		return
	var plume := Discharge.part(streak,PROFILE[gun],TINT[gun])
	plume.rotation.y = PI
	plume.scale = SCALE[gun]
	plume.position.z = -0.14
	if gun==3:
		# Overdrive leaves two offset pink fins flanking the tracer.
		var twin := Discharge.part(streak,"Petal",TINT[gun])
		twin.rotation = Vector3(0,PI,PI)
		twin.scale = plume.scale
		plume.position.x = 0.056
		twin.position = Vector3(-0.056,0,-0.14)

static func _fade(t: Tween, node: MeshInstance3D, seconds: float, delay := 0.0):
	var mat := node.material_override as ShaderMaterial
	t.tween_method(func(amount: float): mat.set_shader_parameter("energy",amount),1.0,0.0,seconds).set_delay(delay)

static func _pulse(group: Node3D, t: Tween, tint: Color, reach: float, seconds: float, delay := 0.0):
	var wave := Discharge.part(group,"Wave",tint)
	wave.rotation.x = PI/2
	wave.scale = Vector3.ONE*0.04
	wave.visible = delay==0.0
	if delay>0.0:
		t.tween_callback(wave.show).set_delay(delay)
	t.tween_property(wave,"scale",Vector3.ONE*reach,seconds).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT).set_delay(delay)
	_fade(t,wave,seconds,delay)

static func _well(group: Node3D, t: Tween, tint: Color):
	var center := MeshInstance3D.new()
	center.mesh = SphereMesh.new()
	var mat := StandardMaterial3D.new()
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.albedo_color = Color("100522")
	center.material_override = mat
	center.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	group.add_child(center)
	center.scale = Vector3.ONE*0.74
	t.tween_property(center,"scale",Vector3.ONE*0.01,0.22).set_delay(1.78)
	# Inward ripples mark the pull radius before the single outward burst.
	for i in 3:
		var disk := Discharge.part(group,"Wave",tint)
		disk.rotation.x = PI/2
		disk.scale = Vector3.ONE*5
		disk.visible = i==0
		t.tween_callback(disk.show).set_delay(i*0.60)
		t.tween_property(disk,"scale",Vector3.ONE*0.18,0.8).set_delay(i*0.60).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
		_fade(t,disk,0.05,i*0.60+0.75)
	for signum in [-1,1]:
		var swirl := Discharge.part(group,"Vortex",tint.lightened(0.18))
		swirl.rotation.x = PI/2+signum*0.4
		swirl.scale = Vector3(8,8,1)
		swirl.position.y = -0.15
		t.tween_property(swirl,"rotation:z",signum*TAU*2.0,2.0)
		t.tween_property(swirl,"scale",Vector3.ONE*0.01,0.22).set_delay(1.78)
		_fade(t,swirl,0.2,1.8)
	_pulse(group,t,tint.lightened(0.36),5,0.32,2.0)

static func _arc(group: Node3D, t: Tween, delta: Vector3, tint: Color):
	if delta.is_zero_approx():
		return
	# Crossed ribbons stay visible from either side. Use a deterministic
	# zigzag so cosmetic effects never consume the host's gameplay RNG.
	var axis := delta.normalized()
	var side := axis.cross(Vector3.UP if absf(axis.y)<0.96 else Vector3.RIGHT).normalized()
	var up := axis.cross(side)
	var ribbon := ImmediateMesh.new()
	var beam := MeshInstance3D.new()
	beam.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	beam.mesh = ribbon
	var mat := ShaderMaterial.new()
	mat.shader = preload("res://shot_energy.gdshader")
	mat.set_shader_parameter("tint",tint)
	beam.material_override = mat
	group.add_child(beam)
	var steps := clampi(ceili(delta.length()*4),4,24)
	var amplitude := minf(0.14,delta.length()*0.09)
	for width in [side,up]:
		for signum in [-1,1]:
			ribbon.surface_begin(Mesh.PRIMITIVE_TRIANGLE_STRIP)
			for i in steps+1:
				var point := delta*(float(i)/steps)
				if i>0 and i<steps:
					point += (side*sin(i*4.1)+up*cos(i*2.7))*amplitude
				ribbon.surface_set_uv(Vector2(.65,0))
				ribbon.surface_add_vertex(point)
				ribbon.surface_set_uv(Vector2(0,1))
				ribbon.surface_add_vertex(point+width*signum*0.065)
			ribbon.surface_end()
	_fade(t,beam,0.21)

static func burst(parent: Node3D, gun: int, at: Vector3, end: Vector3):
	if gun==3 or gun<0 or gun>=TINT.size() or (gun==1 and at.is_equal_approx(end)):
		return
	var group := Node3D.new()
	parent.add_child(group)
	group.global_transform = Transform3D(Basis.IDENTITY,at)
	var t := group.create_tween().set_parallel()
	var tint: Color = TINT[gun]
	match gun:
		0,5:
			var reach := 2.0 if gun==0 else 3.0
			_pulse(group,t,tint,reach,0.29)
			for signum in [-1,1]:
				var flare := Discharge.part(group,"Sparks",tint.lightened(0.2))
				flare.rotation.x = PI/2*signum
				t.tween_property(flare,"scale",Vector3.ONE*reach*1.8,0.23).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
				_fade(t,flare,0.23)
		1:
			_arc(group,t,end-at,tint)
		2:
			var flame := Discharge.part(group,"Crown",tint)
			flame.rotation.x = PI/2
			flame.scale = Vector3(1.8,1.8,1.2)
			t.tween_property(flame,"scale",Vector3(1,1,3.4),0.4)
			t.tween_property(flame,"position:y",0.36,0.4)
			_fade(t,flame,0.4)
		4:
			var cut := Discharge.part(group,"Arc",tint)
			if not at.is_equal_approx(end):
				var axis := (end-at).normalized()
				cut.look_at(end,Vector3.UP if absf(axis.y)<0.96 else Vector3.RIGHT)
			t.tween_property(cut,"scale",Vector3(2,2,3),0.17)
			_fade(t,cut,0.17)
		6:
			for i in 3:
				_pulse(group,t,tint,4,0.48,i*0.36)
		7:
			_well(group,t,tint)
	t.chain().tween_callback(group.queue_free)
