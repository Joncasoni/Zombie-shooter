extends SceneTree
const Actor = preload("res://actor.gd")
var g
var p
var failures := 0
func check(ok: bool, label: String):
	if not ok:
		printerr("FAIL ",label)
		failures += 1
func _initialize():
	run.call_deferred()

func spawn():
	g.spawn_delay=1
	g.pressure[0]=0.01
	g.seals[0]=0
	g.breaches(0.02,[p])
	return g.infected[g.serial]

func run():
	g=load("res://main.tscn").instantiate()
	root.add_child(g)
	g.begin("solo")
	g.set_physics_process(false)
	p=g.players[1]
	for frame in 8: await physics_frame
	for n in [5,9,10,11,15,20,30,40,50,60,100]:
		g.wave=n-1
		g.next_wave()
		for i in 4:
			var a=spawn()
			if n in [10,30,50]:
				check(a.species==Actor.Species.NEEDLEBACK,"Needleback only")
			elif n in [20,40,60,100]:
				check(a.species==(Actor.Species.ORACLE if i==0 else Actor.Species.HUNTER),"one Oracle and regular Hunters")
			else:
				check(a.species<=Actor.Species.WARDEN,"original population")
			g.infected.erase(g.serial)
			a.free()
	g.wave=10
	var z=spawn()
	z.position=Vector3(0,0,0)
	p.position=Vector3(0,0,-1)
	g.chase(z,[p],0.016)
	check(p.hp==100 and z.cooldown>Actor.STRIKE_INTERVAL,"sting warning")
	p.position=Vector3(1,0,0)
	for i in 30: g.chase(z,[p],0.016)
	check(p.hp==100,"sidestep")
	z.cooldown=0
	g.chase(z,[p],0.016)
	for i in 32: g.chase(z,[p],0.016)
	check(p.hp==66,"single sting")
	g.infected.erase(g.serial)
	z.free()
	g.wave=19
	g.next_wave()
	var boss=spawn()
	boss.position=Vector3(0,0,-3)
	p.position=Vector3(0,0,3)
	var beam=boss.eclipse
	for crouch in [false,true]:
		p.hp=100
		p.crouched=crouch
		beam.cooldown=0
		beam.tick(0.016,p,[p])
		for i in 80: beam.tick(1.0/60,p,[p])
		check(beam.phase>0 and p.hp==100,"warning before sweep")
		for i in 110: beam.tick(1.0/60,p,[p])
		check(p.hp==(100 if crouch else 66),"crouch and single beam hit")
	p.crouched=false
	p.hp=100
	beam.cooldown=0
	beam.tick(0.016,p,[p])
	var cover=g.station.block(Vector3(0,1,0),Vector3(2,2,0.5),Color.BLACK)
	await physics_frame
	for i in 190: beam.tick(1.0/60,p,[p])
	check(p.hp==100,"cover blocks active sweep")
	cover.free()
	g.view.update_display(p,0.016)
	check(g.view.boss_status.visible,"boss health display")
	g.leave()
	g.queue_free()
	await create_timer(0.4).timeout
	print("Encounter failures: ",failures)
	quit(1 if failures else 0)
