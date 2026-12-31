extends SceneTree

const Armory := preload("res://armory.gd")
const Hands := preload("res://hands.gd")
const HIP := Vector3(0.21,-0.215,-0.385)
var failures := 0

func check(ok: bool, title: String):
	if not ok:
		printerr("FAIL ",title)
		failures += 1

func _initialize():
	run.call_deferred()

func run():
	var recoil := []
	for index in 3:
		var gun := Armory.new()
		root.add_child(gun)
		gun.build(index,0)
		var hands := Hands.new(gun,index)
		hands.animate(0.1,false,0,false,HIP,0)
		var rest := gun.transform
		var palm := hands.left.position
		check(gun.magazine.position==gun.mag_rest,"magazine seated at rest")
		hands.animate(0.016,true,0,false,HIP,0)
		recoil.append(gun.rotation.x)
		check(gun.slider.position.z>0 and gun.position.z>rest.origin.z,"slide and recoil")
		hands.animate(0.29,false,0,false,HIP,0)
		check((gun.pump_grip.position.z>0)==(index==2),"pump action only on Hatchjaw")
		if index==2:
			check(hands.left.position.z>palm.z,"support hand follows pump")
		hands.animate(0.6,false,0.25,false,HIP,0)
		var grip := hands.left.position-gun.magazine.position
		hands.animate(0.1,false,0.39,false,HIP,0)
		check(gun.magazine.position.y<gun.mag_rest.y-0.12,"magazine removed")
		check((hands.left.position-gun.magazine.position).is_equal_approx(grip),"hand stays on magazine")
		# An interrupted reload immediately returns to an ordinary firing pose.
		hands.animate(0.1,false,0,false,HIP,0)
		check(gun.transform.is_equal_approx(rest) and hands.left.position==palm and gun.magazine.position==gun.mag_rest,"cancel and reset")
		for step in range(1,101):
			hands.animate(0.01,false,step/100.0,false,HIP,0)
			check(gun.transform.is_finite() and hands.arms[0].transform.is_finite(),"finite pose")
		check(gun.magazine.position==gun.mag_rest and hands.left.position==palm,"completed reload")
		gun.free()
	check(recoil[2]>recoil[0] and recoil[0]>recoil[1],"weapon recoil strengths")
	print("Hands failures: ",failures)
	quit(1 if failures else 0)
