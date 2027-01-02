extends SceneTree

var failures := 0

func check(ok: bool, label: String):
	if not ok:
		printerr("FAIL ",label)
		failures += 1

func _initialize():
	run.call_deferred()

func run():
	var g = load("res://main.tscn").instantiate()
	root.add_child(g)
	g.begin("solo")
	var p = g.players[1]
	for i in 12:
		await physics_frame
	p.move = Vector2.UP
	p.buttons = g.SPRINT
	p.walk(0.016)
	p.buttons |= p.CROUCH
	p.walk(0.016)
	check(p.slide_left>0 and p.velocity.length()>6,"slide launch")
	for i in 42:
		p.walk(0.016)
	check(p.slide_left==0 and p.crouched and p.eye<1.1,"finish low")
	p.buttons = g.SPRINT
	for i in 215:
		p.walk(0.016)
	check(p.exhausted and not p.sprinting,"finite sprint")
	p.buttons = 0
	for i in 300:
		p.walk(0.016)
	check(p.stamina==4 and p.eye==1.57,"recovery")
	g.station.set_doors(15)
	p.position = g.Station.STATIONS[2]+Vector3.BACK
	p.points = 950
	p.offer = 4 # A gun fills slot two. A random Cyber Grenade would leave it empty.
	p.buttons = g.USE
	g.handle_gun(p,0.016)
	check(p.slot==0 and p.points==950,"offline")
	p.position = g.Station.BREAKER+Vector3.FORWARD
	p.buttons = g.REPAIR
	p.rotation.y = 0
	g.handle_gun(p,0.016)
	check(g.station.breaker.owner_id==0,"must face breaker")
	p.rotation.y = PI
	g.handle_gun(p,0.016)
	g.advance_breaker(0.45)
	check(not g.station.powered and g.station.breaker.owner_id==1,"mid pull")
	p.buttons = 0
	g.advance_breaker(0.4)
	check(not g.station.powered and g.station.breaker.owner_id==0,"release cancels")
	p.buttons = g.REPAIR
	g.handle_gun(p,0.016)
	g.advance_breaker(0.8)
	p.buttons = g.USE
	p.rotation.y = 0
	p.position = g.Station.STATIONS[2]+Vector3.BACK
	g.handle_gun(p,0.016)
	check(g.station.powered and p.slot==1 and p.points==0,"grid purchase")
	p.position = Vector3.ZERO
	g.wave = 4
	g.next_wave()
	g.pressure[0] = 0.01
	g.seals[0] = 0
	g.spawn_delay = 1
	g.breaches(0.02,[p])
	var z = g.infected.values()[0]
	check(z.species==p.Species.SIPHON and z.hp>156,"surge spawn")
	z.position = Vector3.FORWARD
	for i in 3:
		z.cooldown = 0
		g.chase(z,[p],0.016)
		check((p.hp>0)==(i<2) and p.stamina==0,"three hits and drain")
	g.next_wave()
	check(g.elite_budget==0,"ordinary round")
	g.wave = 99
	g.next_wave()
	check(g.oracle_pending and g.remaining>1,"round 100 includes Oracle and regular aliens")
	g.leave()
	await physics_frame
	g.begin("solo")
	check(not g.station.powered,"reset grid")
	g.leave()
	g.feedback.menu_music.stop()
	g.feedback.map_music.stop()
	await create_timer(0.15).timeout
	g.queue_free()
	await create_timer(0.25).timeout
	print("Surge failures: ",failures)
	quit(1 if failures else 0)
