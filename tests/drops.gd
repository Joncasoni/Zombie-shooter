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

func run():
	game = load("res://main.tscn").instantiate()
	root.add_child(game)
	game.begin("solo")
	await physics_frame
	await physics_frame
	game.loot_rng.seed = 43
	var p = game.players[1]
	p.position = Vector3(0,0.03,3)
	var point := Vector3(0,0.03,0.8)
	game.wave = 4
	game.resolve_kill(p,target(point))
	check(count_kind(game.Pickup.AMMO)==0,"no guaranteed ammo before round five")
	game.next_wave()
	game.resolve_kill(p,target(point))
	game.resolve_kill(p,target(point))
	game.advance_drops(0.01)
	check(count_kind(game.Pickup.AMMO)==1,"first kill on round five drops ammo once")
	p.position = point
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
	# Force an ordinary kill to pass the rare-drop roll without relying on global RNG.
	var probe := RandomNumberGenerator.new()
	probe.seed = 7
	var before := probe.state
	while probe.randf()>=game.SWORD_CHANCE:
		before = probe.state
	game.loot_rng.state = before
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
	game.wave = 9
	game.next_wave()
	game.resolve_kill(p,target(point))
	check(count_kind(game.Pickup.AMMO)==1,"guaranteed ammo repeats on round ten")
	game.advance_drops(26.0)
	check(game.drops.is_empty(),"abandoned drops expire")
	game.leave()
	await physics_frame
	game.queue_free()
	await create_timer(0.25).timeout
	print("Drop failures: ",failures)
	quit(1 if failures else 0)
