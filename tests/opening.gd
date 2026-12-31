extends SceneTree

var failures := 0
func check(ok: bool, label: String):
	if not ok:
		printerr("FAIL ",label)
		failures += 1

func _initialize():
	run.call_deferred()

func run():
	var game = load("res://main.tscn").instantiate()
	root.add_child(game)
	game.begin("solo")
	var p = game.players[1]
	await physics_frame
	await physics_frame
	p.position = Vector3(0,0,2)
	var live := [p]
	for kill in 6:
		for i in 100:
			game.breaches(0.05,live)
			if game.incoming() and game.infected.is_empty():
				break
		for i in 12:
			if game.infected.size():
				break
			game.spawn_delay = 10
			game.breaches(0.35,live)
		check(game.infected.size()==1,"one attacker through vent")
		if game.infected.is_empty():
			break
		var z = game.infected.values()[0]
		check(game.Station.sector(z.position)==0,"spawns confined to watch floor")
		z.position = Vector3(0,0,-2)
		for shot in 3:
			p.shots += 1
			game.shoot(p,p.GUNS[0])
			game.advance_bolts(1.0/60)
			check(z.hp==120-shot*42,"projectile travel")
			for i in 7:
				game.advance_bolts(1.0/60)
			check(game.infected.size()==(0 if shot==2 else 1),"three shot kill")
		game.spawn_delay = 0
	check(p.points==780 and p.kills==6,"solo opening budget")
	game.countdown = 0
	game.simulate(0.016)
	check(game.wave==2 and p.points==780,"no extra solo bonus")
	var vent: int = game.seals.find(0)
	check(vent>=0,"broken seal")
	if vent>=0:
		p.position = game.Station.VENTS[vent]
		p.buttons = 64
		for i in 108:
			game.patch(p,1.0/60)
		check(p.points==810 and game.seals[vent]==3,"patch three panels")
		for i in 36:
			game.patch(p,1.0/60)
		check(p.points==810,"sealed vent does not pay")
		game.pressure[vent] = 0.5
		game.spawn_delay = 15
		game.breaches(0.51,live)
		check(game.seals[vent]==2 and game.infected.is_empty(),"breach delayed by patch")
		for i in 36:
			game.patch(p,1.0/60)
		check(game.seals[vent]==2,"no repairing during attack")
	game.leave()
	await physics_frame
	game.begin("solo")
	check(game.station.opened==0 and game.seals.count(3)==game.Station.VENTS.size() and game.incoming()==0,"fresh match")
	print("Opening failures: ",failures)
	game.leave()
	game.feedback.menu_music.stop()
	game.feedback.map_music.stop()
	await create_timer(0.25).timeout
	game.queue_free()
	await create_timer(0.25).timeout
	quit(1 if failures else 0)
