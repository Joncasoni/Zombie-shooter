extends SceneTree

var game
var failures := 0
var serial := 0

func check(ok: bool, title: String):
	if not ok:
		failures += 1
		printerr("FAIL: ",title)

func _initialize():
	run.call_deferred()

func target(pos: Vector3,health := 0):
	serial += 1
	var actor = game.spawn_at(pos,true)
	actor.hp = health
	game.infected[serial] = actor
	return actor

func count_kind(kind: int) -> int:
	var n := 0
	for drop in game.drops.values():
		if drop.kind==kind:
			n += 1
	return n

func force_roll(low: float,high: float):
	var probe := RandomNumberGenerator.new()
	probe.seed = 7
	for i in 10000:
		var before := probe.state
		var value := probe.randf()
		if value>=low and value<high:
			game.loot_rng.state = before
			return
	check(false,"find drop roll")

func run():
	game = load("res://main.tscn").instantiate()
	var pickup = game.Pickup
	for joint in pickup.JOINTS + ["Pump"]:
		var mesh: ArrayMesh = pickup.kit.geometry(pickup.MODEL,joint)
		check(mesh.get_surface_count()==1 and mesh.get_aabb().has_volume(),"reward mesh "+joint)
		check(mesh==pickup.kit.geometry(pickup.MODEL,joint),"reuse reward mesh "+joint)
		check(mesh.get_aabb().get_longest_axis_size()<0.9,"reward fits pickup space")
	root.add_child(game)
	game.begin("solo")
	await physics_frame
	await physics_frame
	game.loot_rng.seed = 43
	var p = game.players[1]
	p.position = Vector3(0,0.03,3)
	var point := Vector3(0,0.03,0.8)
	game.wave = 4
	game.remaining = 0
	force_roll(0.5,1)
	game.resolve_kill(p,target(point))
	check(game.drops.is_empty(),"no guaranteed ammo on round four")
	game.next_wave()
	game.resolve_kill(p,target(point))
	check(count_kind(game.Pickup.MAX_AMMO)==0,"unspawned enemies prevent early refill")
	game.remaining = 0
	game.pressure[0] = 0.1
	game.resolve_kill(p,target(point))
	check(count_kind(game.Pickup.MAX_AMMO)==0,"pending vent prevents early refill")
	game.pressure[0] = 0
	var last = target(point)
	game.resolve_kill(p,target(point+Vector3.RIGHT))
	check(count_kind(game.Pickup.MAX_AMMO)==0,"remaining alien prevents early refill")
	game.resolve_kill(p,last)
	game.resolve_kill(p,last)
	check(count_kind(game.Pickup.MAX_AMMO)==1,"last kill on round five drops max ammo once")
	game.next_wave()
	p.position = point
	p.magazines[0] = 0
	p.reserves[0] = 0
	p.reload_time = 0.4
	game.add_player(2)
	var ally = game.players[2]
	ally.guns = [1,2]
	ally.magazines = [0,0]
	ally.reserves = [0,0]
	ally.refills = 3
	game.advance_drops(0.01)
	check(p.reload_time==0 and p.magazines==[12,0] and p.reserves==[60,0] and p.infinite_time==0,"starter refilled without granting unlimited ammo")
	check(ally.magazines==[32,8] and ally.reserves==[160,32] and ally.refills==3,"both teammate slots refilled without changing prices")
	game.view.update_display(p,0.016)
	check("MAX AMMO" in game.view.bonus.text,"refill notice")
	game.remove_player(2)
	force_roll(game.SWORD_CHANCE,game.SWORD_CHANCE+game.INFINITE_CHANCE)
	game.resolve_kill(p,target(point))
	check(count_kind(game.Pickup.INFINITE)==1,"rare infinite ammo outside milestone rounds")
	p.magazines[0] = 0
	p.reserves[0] = 0
	p.reload_time = 0.4
	game.advance_drops(0.01)
	check(game.drops.is_empty() and p.infinite_time==30.0 and p.reload_time==0,"walk over ammo to cancel a reload")
	game.add_player(2)
	var teammate = game.players[2]
	check(teammate.infinite_time==30.0,"late join shares the active ammo timer")
	p.buttons = game.FIRE
	game.handle_gun(p,0.01)
	check(p.shots==1 and p.magazines[0]==0 and p.reserves[0]==0,"empty weapon can fire for free")
	force_roll(0.0,game.SWORD_CHANCE)
	game.resolve_kill(p,target(point))
	check(count_kind(game.Pickup.SWORD)==1,"eligible kill can drop a sword")
	game.advance_drops(0.01)
	check(p.sword_time==10 and teammate.sword_time==0,"only the collector equips the sword")
	game.view.update_display(p,0.016)
	check(game.view.knife.plasma.visible and not game.view.weapon.visible and "PLASMA SWORD" in game.view.bonus.text and "INFINITE AMMO" in game.view.bonus.text,"simultaneous timers with sword drawn")
	target(point+Vector3.FORWARD*2.2,850)
	target(point+Vector3.FORWARD*2.2+Vector3.RIGHT,850)
	var behind = target(point+Vector3.BACK,850)
	game.handle_gun(p,0.25)
	check(game.infected.size()==1 and behind.hp==850,"sword cleaves both forward targets only")
	check(p.shots==1,"swing does not fire the gun")
	p.position = Vector3(0,0,-5.2)
	var blocked = target(Vector3(0,0,-6.7),504)
	game.knife_contact(p)
	check(blocked.hp==504,"sword cannot hit through a gate")
	game.handle_gun(p,10.0)
	check(p.sword_time==0 and p.shots==2 and p.magazines[0]==0,"gun returns on sword expiration")
	game.view.update_display(p,0.016)
	check(game.view.weapon.visible and not game.view.knife.visible and "UNLIMITED" in game.view.ammo.text,"return to infinite ammunition display")
	game.handle_gun(p,20.0)
	check(p.infinite_time==0 and p.shots==2,"empty weapon stops firing after expiration")
	for z in game.infected.values():
		z.queue_free()
	game.infected.clear()
	game.wave = 9
	game.next_wave()
	game.remaining = 0
	game.resolve_kill(p,target(point))
	check(count_kind(game.Pickup.MAX_AMMO)==1,"guaranteed ammo repeats on round ten")
	game.advance_drops(26.0)
	check(game.drops.is_empty(),"abandoned drops expire")
	game.leave()
	game.feedback.menu_music.stop()
	game.feedback.map_music.stop()
	await create_timer(0.15).timeout
	await physics_frame
	game.queue_free()
	await create_timer(0.25).timeout
	print("Drop failures: ",failures)
	quit(1 if failures else 0)
