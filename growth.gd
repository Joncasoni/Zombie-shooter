extends RefCounted

# One set of instanced materials per air return. Local seed avoids altering
# spawn, vending and pickup randomness while giving each colony a unique shape.
var seedling := RandomNumberGenerator.new()
var bark := []
var scales := []
var sacs := []
var roots := []
var ball := SphereMesh.new()
var thorn := CylinderMesh.new()

func _init():
	ball.radial_segments = 9
	ball.rings = 5
	thorn.radial_segments = 7
	thorn.top_radius = 0.01
	thorn.bottom_radius = 1
	thorn.height = 1

func clump(at: Vector3,r: Vector3,tilt: float) -> Transform3D:
	return Transform3D(Basis(Vector3.BACK,tilt)*Basis.from_scale(r),at)

func strand(a: Vector3,b: Vector3,c: Vector3,d: Vector3,r: float):
	var prev := a
	for i in range(1,13):
		var t := i/12.0
		var tip := a.bezier_interpolate(b,c,d,t)
		var width := r*(1.04-t*0.94)
		var axis := Basis(Quaternion(Vector3.UP,prev.direction_to(tip)))
		roots.append(Transform3D(axis*Basis.from_scale(Vector3(width,prev.distance_to(tip)+width*0.36,width)),prev.lerp(tip,0.5)))
		prev = tip

func build(root: Node3D,index: int,shell: Material,spore: Material):
	seedling.seed = 301+index*161
	bark.clear()
	scales.clear()
	sacs.clear()
	roots.clear()
	for side in [-1.0,1.0]:
		var h := seedling.randf_range(0.75,1.4)
		if index in [4,5]:
			h *= 0.5 # The upstairs gallery is lower.
		var nest := Vector3(1.15*side,2.37,0.35)
		for j in 6:
			var tip := Vector3(side*(1.26+0.31*j),2.45+h*(2.3-0.35*j),0.35)
			strand(nest,nest+Vector3(-0.52*side,0.9,0.22),tip+Vector3(side*0.6,-0.76,0.0),tip,0.23 if j%2==0 else 0.11)
		for j in 3:
			strand(nest,Vector3(1.75*side,1.87,0.28),Vector3(0.85*side,0.45,0.43),Vector3(side*(1.24+0.32*j),0.12+j*0.27,0.22),0.22-j*0.063)
		for j in 10:
			var a := j*2.4
			var pt := nest+Vector3(side*(0.21+0.26*cos(a)),0.34*sin(a)+0.06*j,0.035*j)
			var size := seedling.randf_range(0.16,0.32)
			bark.append(clump(pt,Vector3(size*1.8,size,size*1.45),side*0.5))
			scales.append(Transform3D(Basis(Vector3.BACK,-side*(0.33+0.44*cos(a)))*Basis.from_scale(Vector3(size*0.56,size*2.8,size*0.52)),pt+Vector3(side*0.14,size,0.05)))
			if j%2==0:
				sacs.append(clump(pt+Vector3.BACK*size*0.74,Vector3(0.115,0.11,0.13),side*0.74))
		# Low resin pools break the straight threshold without hiding repairs.
		for j in 14:
			var size := seedling.randf_range(0.09,0.41)
			var pt := Vector3(side*seedling.randf_range(0.55,1.37),0.009,seedling.randf_range(0.19,1.02))
			bark.append(clump(pt,Vector3(size,0.014,size*1.47),0))
	flush(root,roots,ball,shell)
	flush(root,bark,ball,shell)
	flush(root,scales,thorn,shell)
	flush(root,sacs,ball,spore)

func flush(root: Node3D,items: Array,shape: Mesh,finish: Material):
	var group := MultiMesh.new()
	group.transform_format = MultiMesh.TRANSFORM_3D
	group.mesh = shape
	group.instance_count = items.size()
	for i in items.size():
		group.set_instance_transform(i,items[i])
	var node := MultiMeshInstance3D.new()
	node.multimesh = group
	node.material_override = finish
	node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	node.visibility_range_end = 29.0
	root.add_child(node)
