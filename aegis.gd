extends RefCounted

# Local origin at the centre of the induction ring. Powered batches inherit
# the same visibility as the insignia, including on remote clients.
const IRON := Color("3a465c")
const EDGE := Color("abbfd4")
const RUBBER := Color("121a29")
const BRASS := Color("c87b42")
const ICE := Color("6cecff")
const BLUE := Color("456ffb")
var groups := {}

func plate(point: Vector3, size: Vector3, paint: Color, angle:=0.0):
	if not groups.has(paint):
		groups[paint] = []
	groups[paint].append(Transform3D(Basis(Vector3.BACK,angle).scaled_local(size),point))

func build(station):
	var focus: Node3D = station.emitter
	var chassis := Node3D.new()
	station.add_child(chassis)
	chassis.position = focus.position
	# Segmented outer casing, copper windings, radial locking shoes.
	for i in 48:
		var angle := TAU*i/48
		var ray := Vector3(cos(angle),sin(angle),0)
		plate(ray*2.13+Vector3.BACK*0.24,Vector3(0.19,0.263,0.09),IRON,angle)
		plate(ray*2.065+Vector3.BACK*0.30,Vector3(0.024,0.22,0.02),EDGE,angle)
		plate(ray*1.72,Vector3(0.104,0.20,0.21),BRASS,angle)
		plate(ray*1.64+Vector3.BACK*0.126,Vector3(0.046,0.20,0.045),BLUE,angle)
		if i%6==0:
			plate(ray*2.18+Vector3.BACK*0.06,Vector3(0.58,0.37,0.55),RUBBER,angle)
			plate(ray*2.18+Vector3.BACK*0.35,Vector3(0.47,0.29,0.07),EDGE,angle)
			for j in 3:
				plate(ray*(2.08+j*0.1)+Vector3.BACK*0.395,Vector3(0.038,0.22,0.025),IRON,angle)
		elif i%2==0:
			plate(ray*1.966+Vector3.BACK*0.25,Vector3(0.046,0.12,0.036),ICE,angle)
	# Paired capacitor stacks on the rear wall feed the ring at its axle.
	for s in [-1.0,1.0]:
		var column := Vector3(s*2.98,-0.16,-1.51)
		plate(column,Vector3(0.98,5.12,0.64),RUBBER)
		plate(column+Vector3(s*0.47,0,0.37),Vector3(0.084,5.12,0.08),EDGE)
		for k in 8:
			var cell := column+Vector3(0,2.13-0.61*k,0.38)
			plate(cell,Vector3(0.78,0.52,0.19),IRON)
			for m in 3:
				plate(cell+Vector3(0,m*0.118-0.118,0.107),Vector3(0.64,0.074,0.032),BRASS)
			plate(cell+Vector3(-s*0.26,0,0.13),Vector3(0.057,0.38,0.04),BLUE)
		plate(Vector3(s*2.33,0,-0.61),Vector3(0.54,0.52,1.31),IRON)
		for k in 5:
			plate(Vector3(s*2.33,0,-0.31-k*0.19),Vector3(0.61,0.59,0.078),BRASS)
		# Console ends and coolant slots sit below the original price strip.
		plate(Vector3(1.55*s,-2.69,0.61),Vector3(0.15,1.23,0.16),IRON)
		plate(Vector3(1.55*s,-2.67,0.698),Vector3(0.044,0.68,0.022),EDGE)
		plate(Vector3(0.86*s,-3.08,0.577),Vector3(1.02,0.41,0.063),RUBBER)
		for k in 10:
			plate(Vector3(s*(0.44+k*0.093),-3.08,0.62),Vector3(0.054,0.316,0.053),IRON,0.26*s)
		plate(Vector3(s*0.87,-2.08,0.59),Vector3(1.14,0.038,0.05),ICE)
	plate(Vector3(0,-3.06,0.625),Vector3(0.49,0.47,0.13),IRON)
	for i in 4:
		plate(Vector3(0,-3.19+i*0.08,0.71),Vector3(0.28,0.038,0.04),ICE)
	for paint in groups:
		var bright: bool = paint in [ICE,BLUE]
		var material := StandardMaterial3D.new()
		material.albedo_color = paint
		if bright:
			material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
			material.emission_enabled = true
			material.emission = paint
		else:
			material.metallic = 0.42
			material.roughness = 0.41
			material.albedo_texture = preload("res://art/hull.webp")
			material.uv1_triplanar = true
			material.uv1_world_triplanar = true
		var batch := MultiMesh.new()
		batch.transform_format = MultiMesh.TRANSFORM_3D
		batch.mesh = BoxMesh.new()
		batch.mesh.material = material
		batch.instance_count = groups[paint].size()
		for i in batch.instance_count:
			batch.set_instance_transform(i,groups[paint][i])
		var housing := MultiMeshInstance3D.new()
		housing.multimesh = batch
		housing.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		(focus if bright else chassis).add_child(housing)
	project_field(focus)

func project_field(focus: Node3D):
	# One translucent surface behind the existing solid crest.
	var field := MeshInstance3D.new()
	field.mesh = QuadMesh.new()
	field.mesh.size = Vector2(3.34,3.34)
	field.position.z = -0.09
	field.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var paint := ShaderMaterial.new()
	paint.shader = Shader.new()
	paint.shader.code = """
shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never, fog_disabled;

void fragment(){
	vec2 p = (UV - 0.5) * 3.34;
	float r = length(p);
	vec2 grid = p * 7.0;
	vec2 tile = vec2(1.0, 1.732051);
	vec2 a = mod(grid, tile) - 0.5 * tile;
	vec2 b = mod(grid + tile * 0.5, tile) - 0.5 * tile;
	vec2 cell = abs(dot(a,a) < dot(b,b) ? a : b);
	float border = max(cell.x, dot(cell, vec2(0.5,0.866025)));
	float aa = max(fwidth(border),0.018);
	float hex = smoothstep(0.455-aa,0.455+aa,border);
	float pulse = abs(r - (fract(TIME*0.33)*2.1-0.2));
	float wave = 1.0 - smoothstep(0.0,0.16,pulse);
	float rim = smoothstep(1.23,1.64,r);
	float inside = 1.0 - smoothstep(1.59,1.66,r);
	ALBEDO = mix(vec3(0.008,0.04,0.19),vec3(0.03,0.64,0.96),0.32*hex+0.42*rim+0.25*wave);
	ALPHA = inside * (0.46+0.28*hex+0.18*wave);
}
"""
	field.material_override = paint
	focus.add_child(field)
