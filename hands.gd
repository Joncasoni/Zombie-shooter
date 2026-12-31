extends RefCounted

# Everything is in weapon space except the elbow anchors, fixed below the camera.
const Armory := preload("res://armory.gd")
const RUBBER := Color("1a2229")
const CLOTH := Color("394750")
const PANEL := Color("566977")
const STITCH := Color("ba703e")
const SUPPORT := [Vector3(-0.087,-0.124,-0.064),Vector3(-0.085,-0.095,-0.372),Vector3(-0.099,-0.112,-0.43)]
var gun: Armory
var kind: int
var left := Node3D.new()
var trigger := Node3D.new()
var fingers := []
var arms := []
var joint := SphereMesh.new()
var since_shot := 1.0

func pad(parent: Node3D, at: Vector3, size: Vector3, tint: Color, tilt:=0.0):
	var mesh := MeshInstance3D.new()
	mesh.mesh = joint
	mesh.scale = size
	mesh.rotation.z = tilt
	return gun.finish(mesh,at,tint,false,parent)

func _init(model: Armory, index: int):
	gun = model
	kind = index
	joint.radial_segments = 12
	joint.rings = 6
	gun.add_child(left)
	gun.add_child(trigger)
	# The right palm, thumb and three curled fingers enclose the grip.
	pad(gun,Vector3(0.044,-0.133,0.039),Vector3(0.093,0.142,0.151),CLOTH)
	pad(gun,Vector3(0.016,-0.122,0.081),Vector3(0.117,0.102,0.084),RUBBER)
	pad(gun,Vector3(-0.05,-0.088,0.013),Vector3(0.043,0.045,0.144),CLOTH).rotation.x = 0.22
	for i in 3:
		var base := Vector3(0,-0.125-i*0.029,-0.045+i*0.009)
		pad(gun,base,Vector3(0.137,0.037,0.046),RUBBER)
		pad(gun,base+Vector3(-0.046,0,0.028),Vector3(0.042,0.036,0.079),CLOTH)
	trigger.position = Vector3(0.06,-0.092,0)
	pad(trigger,Vector3(0,0,-0.054),Vector3(0.041,0.039,0.139),CLOTH)
	pad(trigger,Vector3(-0.029,0,-0.109),Vector3(0.089,0.036,0.041),RUBBER)
	# The left glove cups the fore-end, then turns under the magazine floorplate.
	pad(left,Vector3.ZERO,Vector3(0.079,0.124,0.148),CLOTH)
	pad(left,Vector3(0.019,0.051,-0.035),Vector3(0.047,0.058,0.149),RUBBER,-0.25)
	gun.shell(Vector3(-0.035,0,0),0.021,0.076,0.09,0.008,PANEL,left)
	gun.box(Vector3(-0.046,0,0.023),Vector3(0.003,0.062,0.01),STITCH,false,left)
	for i in 4:
		var digit := Node3D.new()
		left.add_child(digit)
		digit.position = Vector3(0.005,-0.037,-0.052+i*0.032)
		fingers.append(digit)
		pad(digit,Vector3(0.039,-0.01,0),Vector3(0.121,0.047,0.038),RUBBER)
		pad(digit,Vector3(0.094,0.009,0),Vector3(0.071,0.036,0.036),CLOTH,0.82)
		pad(digit,Vector3(0,-0.012,0),Vector3(0.05,0.04,0.032),PANEL)
	# Sleeve, wrist seal, fastener and a pair of woven reinforcement bands.
	for side in [-1,1]:
		var arm := Node3D.new()
		gun.add_child(arm)
		arms.append(arm)
		gun.barrel(Vector3(0,0,0.265),0.08,0.47,CLOTH,false,arm)
		gun.barrel(Vector3(0,0,0.025),0.065,0.083,RUBBER,false,arm)
		for z in [0.065,0.082,0.177]:
			gun.barrel(Vector3(0,0,z),0.084,0.011,RUBBER,false,arm)
		gun.shell(Vector3(0,0.07,0.123),0.099,0.038,0.096,0.012,PANEL,arm)
		gun.box(Vector3(0,0.09,0.103),Vector3(0.071,0.004,0.013),STITCH,false,arm)

func sleeve(index: int, start: Vector3, end: Vector3):
	var arm: Node3D = arms[index]
	arm.position = start
	var delta := gun.transform.affine_inverse()*end-start
	arm.basis = Basis.looking_at(-delta,Vector3.UP).scaled_local(Vector3(1,1,delta.length()*2))

# Use reload progress from the simulation. No delayed callbacks survive a swap or melee.
func animate(dt: float, fired: bool, t: float, ads: bool, dest: Vector3, slide: float):
	since_shot = 0.0 if fired else since_shot+dt
	var kick := 1.0-smoothstep(0.0,[0.145,0.093,0.256][kind],since_shot)
	var spring := smoothstep(0.04,0.11,since_shot)*(1.0-smoothstep(0.11,0.22,since_shot))
	var recoil := (kick-0.13*spring)*(0.64 if ads else 1.0)
	var lift := smoothstep(0.0,0.22,t)*(1.0-smoothstep(0.79,1.0,t))
	var grab := smoothstep(0.03,0.24,t)*(1.0-smoothstep(0.72,0.9,t))
	var extract := smoothstep(0.24,0.4,t)*(1.0-smoothstep(0.58,0.72,t))
	var stow := smoothstep(0.37,0.48,t)*(1.0-smoothstep(0.49,0.6,t))
	var seat := smoothstep(0.685,0.72,t)*(1.0-smoothstep(0.72,0.78,t))
	var rack := smoothstep(0.79,0.866,t)*(1.0-smoothstep(0.866,0.928,t))
	var pump := smoothstep(0.135,0.29,since_shot)*(1.0-smoothstep(0.30,0.46,since_shot))
	gun.pump_grip.position.z = 0.089*maxf(pump,rack) if kind==2 else 0.0
	gun.slider.position.z = maxf(kick*0.035,rack*0.044 if kind!=2 else 0.0)
	trigger.rotation.y = 0.15*kick-0.34*lift
	gun.magazine.position = gun.mag_rest+Vector3(0,(-0.15 if kind==0 else -0.198)*extract,0.045*extract if kind==0 else 0.0)
	gun.magazine.position += Vector3(0.24,-0.48,0.04)*stow
	gun.magazine.rotation.z = 0.22*stow
	var hold: Vector3 = SUPPORT[kind]+Vector3.BACK*gun.pump_grip.position.z
	var bottom: Vector3 = gun.magazine.position+Vector3([-0.067,-0.073,-0.093][kind],[-0.052,-0.074,-0.049][kind],0.0)
	left.position = hold.lerp(bottom,grab)
	left.position += Vector3(-0.08,-0.072,0)*(4*grab*(1.0-grab))
	left.rotation.z = -0.12+0.2*grab+gun.magazine.rotation.z
	for f in fingers:
		f.rotation.z = -0.41*(4*grab*(1.0-grab))
	if not ads:
		dest += Vector3(0,0.024,-0.068)
	dest += Vector3(0.035,0.147 if kind==0 else 0.116,-0.094 if kind==0 else -0.058)*lift+Vector3.UP*seat*0.017
	dest.z += recoil*[0.042,0.034,0.079][kind]
	gun.position = gun.position.lerp(dest,minf(dt*23,1))
	gun.rotation = Vector3(recoil*[0.118,0.05,0.172][kind]+lift*0.11,
		(0.0 if ads else 0.065)+0.49*lift,-lift*0.84-slide*0.38+0.025*recoil)
	sleeve(0,left.position+Vector3(-0.015,-0.018,0.04),Vector3(-0.38,-0.45,-0.012))
	sleeve(1,Vector3(0.042,-0.141,0.077),Vector3(0.4,-0.415,0.04))
