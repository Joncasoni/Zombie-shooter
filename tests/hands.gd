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
	for index in preload("res://actor.gd").GUNS.size():
		var gun := Armory.new()
		root.add_child(gun)
		gun.build(index,0)
		if index==1:
			check(gun.has_node("Frame_jade") and gun.slider.has_node("Slide_steel"),"Blender frame and slide attached")
			check(gun.magazine.has_node("Magazine_rubber") and gun.cells.size()==6,"Blender magazine and charge display")
			gun.show_charge(0.5,0)
			check(gun.cells[2].visible and not gun.cells[3].visible,"half charge")
		var hands := Hands.new(gun,index)
		hands.animate(0.1,false,0,false,HIP,0)
		var rest := gun.transform
		var palm := hands.left.position
		check(gun.magazine.position==gun.mag_rest,"magazine seated at rest")
		hands.animate(0.016,true,0,false,HIP,0)
		recoil.append(gun.rotation.x)
		check(gun.slider.position.z>0 and gun.position.z>rest.origin.z,"slide and recoil")
		hands.animate(0.29,false,0,false,HIP,0)
		check((gun.pump_grip.position.z>0)==(index in [2,5]),"pump action on Hatchjaw and Sunmaul")
		if index in [2,5]:
			check(hands.left.position.z>palm.z,"support hand follows pump")
		hands.animate(0.6,false,0.31,false,HIP,0)
		var grip := (hands.left.position-gun.magazine.position).rotated(Vector3.UP,-gun.magazine.rotation.y)
		hands.animate(0.1,false,0.42,false,HIP,0)
		check(gun.magazine.position.y<gun.mag_rest.y-0.12,"magazine removed")
		check((hands.left.position-gun.magazine.position).is_equal_approx(grip.rotated(Vector3.UP,gun.magazine.rotation.y)),"hand stays on magazine")
		check((gun.magazine.rotation.y>0)==(index==7),"Null Choir twists its cell")
		# An interrupted reload immediately returns to an ordinary firing pose.
		hands.animate(0.1,false,0,false,HIP,0)
		check(gun.transform.is_equal_approx(rest) and hands.left.position==palm and gun.magazine.position==gun.mag_rest,"cancel and reset")
		for step in range(1,101):
			hands.animate(0.01,false,step/100.0,false,HIP,0)
			check(gun.transform.is_finite() and hands.arms[0].transform.is_finite(),"finite pose")
		check(gun.magazine.position==gun.mag_rest and hands.left.position==palm,"completed reload")
		check(is_zero_approx(gun.magazine.rotation.y),"cell locked")
		var aim := Vector3(0,-Hands.SIGHT[index],-0.31)
		hands.animate(0.1,false,0,true,aim,0)
		check(gun.position.is_equal_approx(aim) and gun.rotation.is_zero_approx(),"aimed resting pose")
		hands.animate(0.016,true,0,true,aim,0)
		check(gun.rotation.x<recoil.back(),"aim reduces muzzle rise")
		gun.free()
	check(recoil[2]>recoil[0] and recoil[0]>recoil[1],"weapon recoil strengths")
	check(recoil[3]<recoil[6] and recoil[6]<recoil[7] and recoil[7]<recoil[4] and recoil[4]<recoil[5],"vending gun recoil strengths")
	print("Hands failures: ",failures)
	quit(1 if failures else 0)
