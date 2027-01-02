extends SceneTree
const Actor = preload("res://actor.gd")
var failures := 0

func check(ok: bool, message: String):
	if not ok:
		printerr("FAIL ",message)
		failures += 1

func _initialize():
	run.call_deferred()

func run():
	for kind in 5:
		var z := Actor.new()
		z.setup(true)
		root.add_child(z)
		z.specialize(kind)
		var planted := 0
		var worst := 0.0
		for frame in 120:
			var old := z.anchors.duplicate()
			var feet := [z.feet[0].global_position,z.feet[1].global_position]
			z.rotation.y += 0.017
			z.position -= z.basis.z*0.035
			z.animate(1.0/60,2.1)
			for i in 2:
				if old[i].is_finite() and z.anchors[i]==old[i]:
					planted += 1
					var drift: Vector3 = z.feet[i].global_position-feet[i]
					worst = maxf(worst,Vector2(drift.x,drift.z).length())
		print(kind," planted frames ",planted," peak slip ",worst)
		check(planted>60 and worst<0.012,"support ankle follows deck")
		z.rotation.y += PI/2
		var origin := z.transform
		z.animate(1.0/60,0)
		check(absf(z.turn_lag)>0.25 and absf(z.turn_lag)<0.65,"bounded pivot")
		for frame in 60:
			z.animate(1.0/60,0)
		check(absf(z.turn_lag)<0.001,"pivot settles")
		z.cooldown = z.STRIKE_INTERVAL+0.15 if kind in [0,3] else 0.15
		var clock := z.cooldown
		z.animate(0.016,0)
		check(z.brace_angle(0).length()>0.05 and z.cooldown==clock,"brace without retiming")
		z.cooldown = z.STRIKE_INTERVAL
		z.animate(0.016,0)
		check(z.brace_angle(0).is_zero_approx() and z.transform==origin,"clean contact")
		var height := (z.model.transform*z.HIP).y
		z.hp -= 1
		z.animate(z.HIT_DURATION[kind]*0.25,0)
		check((z.model.transform*z.HIP).y<height and z.transform==origin,"impact flexes knees only on rig")
		z.position.x += 12
		z.animate(0.016,0)
		check(z.anchors==[Vector3.INF,Vector3.INF],"release after snap")
		z.free()
	quit(1 if failures else 0)
