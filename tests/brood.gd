extends SceneTree

const Actor = preload("res://actor.gd")
var failures := 0

func check(ok: bool, reason: String):
	if not ok:
		printerr("FAIL ",reason)
		failures += 1

func _initialize():
	run.call_deferred()

func run():
	for kind in 5:
		var alien := Actor.new()
		alien.setup(true)
		root.add_child(alien)
		alien.specialize(kind)
		var original := alien.skull
		alien.specialize(kind)
		check(original==alien.skull and alien.model.get_child_count()==1,"one rig per spawn")
		check(is_equal_approx(alien.collider.shape.height,1.85) and is_equal_approx(alien.collider.shape.radius,0.34),"collision capsule")
		var parts := alien.model.find_children("*","MeshInstance3D",true,false)
		check(parts.size()==[14,14,14,17,15][kind],"complete skeleton")
		for piece in parts:
			check(piece.mesh.get_surface_count()==1 and piece.material_override==alien.brood_material,"single surface per segment")
		for frame in 90:
			alien.position.z -= 0.043
			alien.animate(1.0/60.0,2.58)
			for i in 2:
				var heel := alien.feet[i].global_position.y
				check(heel>=0.072 and heel<0.27,"heel height %d / %f"%[kind,heel])
				check(alien.forearms[i].global_transform.is_finite(),"elbow articulation")
		var resting := alien.forearms[1].rotation
		alien.cooldown = alien.STRIKE_INTERVAL
		alien.animate(0.05,0)
		check(alien.forearms[1].rotation!=resting,"strike pose")
		if kind < 3:
			var anchor := alien.transform
			alien.sample_attack(0.0)
			var contact := alien.joint_angle(0)
			alien.sample_attack(-0.55)
			var idle := alien.joint_angle(0)
			check(contact.distance_to(idle)>0.1,"body commits at contact")
			alien.sample_attack(alien.RECOVERY[kind])
			check(idle.is_equal_approx(alien.joint_angle(0)),"returns to idle")
			for frame in 102:
				alien.cooldown = maxf(0,alien.STRIKE_INTERVAL+0.55-frame/60.0)
				alien.animate(1.0/60,0)
				check(alien.transform==anchor and alien.skull.global_transform.is_finite(),"stable strike root")
		var origin := alien.transform
		var timing := alien.cooldown
		var eye := alien.halo.global_transform if kind==4 else Transform3D.IDENTITY
		alien.hp -= 1
		alien.animate(alien.HIT_DURATION[kind]*0.25,0)
		check(alien.hit_pose[0].length()>0.05,"chest reacts")
		check(alien.brood_material.get_shader_parameter("impact")>0,"impact glow")
		for frame in 60:
			alien.hp -= 1
			alien.animate(1.0/60,0)
			check(alien.transform==origin and alien.cooldown==timing,"visual impact only")
			check(alien.hit_pose[0].length()<0.6,"bounded rapid hits")
			if kind==4:
				check(eye.is_equal_approx(alien.halo.global_transform),"stable eye")
		alien.animate(0.4,0)
		check(alien.hit_pose[0].is_zero_approx(),"impact settled")
		check(alien.brood_material.get_shader_parameter("impact")==0.0,"impact fades")
		alien.collapse(0.81)
		check(alien.brood_material.get_shader_parameter("life")==0.0,"glow extinguished")
		alien.free()
		for direction in [-1,1]:
			var sample := Actor.new()
			sample.setup(true)
			root.add_child(sample)
			sample.specialize(kind)
			sample.fall_side = direction
			sample.cooldown = sample.STRIKE_INTERVAL
			sample.animate(0.016,0)
			var arm: Transform3D = sample.arms[1].global_transform
			sample.collapse(0.0)
			check(arm.is_equal_approx(sample.arms[1].global_transform),"no snap at death")
			for step in 56:
				check(not sample.collapse(1.0/60),"body persists until cleanup")
				check(sample.model.transform.is_finite() and sample.position==Vector3.ZERO,"bounded root")
			for foot in sample.feet:
				check(foot.global_position.y>0 and foot.global_position.y<0.26,"ankles above deck")
			check(sample.collapse(0.51),"cleanup after 1.44 s")
			sample.free()
	print("Brood failures: ",failures)
	quit(1 if failures else 0)
