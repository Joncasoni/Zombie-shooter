extends SceneTree
const Actor = preload("res://actor.gd")
const Plasma = preload("res://plasma.gd")
var game
var failures := 0

func check(ok: bool, reason: String):
	if not ok:
		printerr("FAIL ",reason)
		failures += 1

func _initialize():
	run.call_deferred()

func run():
	game = preload("res://main.tscn").instantiate()
	root.add_child(game)
	game.begin("solo")
	game.set_physics_process(false)
	var p: Actor = game.players[1]
	p.position = Vector3(0,0,4)
	p.guns = [6,6]
	p.evolved = [true,false]
	for i in 14:
		check(not p.charged_shot(),"early shock")
	p.swap_guns()
	check(not p.is_evolved() and not p.charged_shot(),"independent duplicate")
	p.refill_loadout()
	p.down(45)
	p.stand_up(100)
	p.swap_guns()
	check(p.charged_shot(),"charge survives swap, revive and refill")
	p.points = 950
	p.offer = 7
	p.buy(2)
	check(not p.is_evolved() and p.weapon==7,"replacement")
	p.evolved[0] = true
	for i in 50:
		check(p.charged_shot()==((i+1)%25==0),"gravity cadence")
	p.guns[0] = 3
	var base := p.fire_interval()
	for i in 12:
		game.shoot(p,Actor.GUNS[3])
	check(is_equal_approx(p.fire_interval(),base/1.35),"ramp cap")
	p.buttons = 0
	game.handle_gun(p,0.02)
	check(p.fire_interval()==base,"ramp resets")
	for shot in game.bolts.get_children():
		shot.free()
	var targets := []
	for i in 5:
		var enemy = game.spawn_at(Vector3(0,0,2-i*1.4),true)
		enemy.hp = 1000
		game.infected[i+1] = enemy
		targets.append(enemy)
	await physics_frame
	p.guns[0] = 4
	game.launch_bolts(p,p.position+Vector3.UP,PackedVector3Array([Vector3.FORWARD]),Vector3.ZERO,4,100,true)
	for i in 15:
		game.advance_bolts(0.016)
	for i in 5:
		check(targets[i].hp==(900 if i<4 else 1000),"rail hit limit "+str(i))
	var z: Actor = targets[0]
	var bolt := Plasma.new()
	bolt.add_child(bolt.streak)
	bolt.shooter = p
	bolt.evolved = true
	var contact := {"position":z.position+Vector3.UP,"normal":Vector3.UP}
	var e = game.evolutions
	bolt.weapon_id = 0
	e.impact(game,bolt,null,contact)
	check(z.hp==855 and targets[1].hp==855 and targets[2].hp==900,"wall splash")
	bolt.weapon_id = 1
	e.impact(game,bolt,z,contact)
	check(z.hp==855 and targets[1].hp==823 and targets[2].hp==878 and targets[3].hp==886 and targets[4].hp==1000,"chain order")
	bolt.weapon_id = 2
	for i in 8:
		e.impact(game,bolt,z,contact)
	e.advance(game,3.0)
	check(z.hp==723 and e.burns.is_empty(),"single ignition")
	targets[1].species = Actor.Species.ORACLE
	bolt.weapon_id = 6
	e.impact(game,bolt,z,contact)
	check(z.stunned==0,"ordinary shot")
	bolt.charged = true
	e.impact(game,bolt,z,contact)
	check(z.stunned>1 and targets[1].stunned==0 and z.hp==628,"shock resistance")
	bolt.weapon_id = 7
	e.impact(game,bolt,z,contact)
	var old: Vector3 = targets[1].position
	var before: Vector3 = targets[2].position
	e.advance(game,0.05)
	check(targets[1].position==old and targets[2].position!=before,"gravity resistance")
	e.advance(game,1.95)
	check(z.hp==228 and e.wells.is_empty(),"collapse")
	for target in targets:
		target.hp = 150
	bolt.weapon_id = 5
	z.hp = 0
	game.resolve_kill(p,z)
	e.impact(game,bolt,z,contact)
	check(p.kills==5 and game.infected.is_empty(),"solar cascade scores once")
	p.bleed_out()
	check(p.evolved==[false,false] and p.evo_charge==[0,0],"death reset")
	bolt.free()
	game.leave()
	game.queue_free()
	await create_timer(0.3).timeout
	print("Evolution failures: ",failures)
	quit(int(failures>0))
