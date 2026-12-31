extends SceneTree

var failures := 0
func check(ok: bool, message: String):
	if not ok:
		failures += 1
		printerr("FAIL ",message)

func _initialize():
	run.call_deferred()

func run():
	var game = load("res://main.tscn").instantiate()
	root.add_child(game)
	game.begin("solo")
	game.set_physics_process(false)
	var p = game.players[1]
	var controls = game.view.controls
	var cfg := ConfigFile.new()
	cfg.set_value("desktop","use",KEY_G)
	cfg.set_value("gamepad","use",JOY_BUTTON_DPAD_RIGHT)
	controls.restore(cfg,false)
	check(controls.desktop.use==KEY_G and controls.desktop.grenade!=KEY_G and controls.pad.use==JOY_BUTTON_DPAD_RIGHT and controls.pad.grenade!=JOY_BUTTON_DPAD_RIGHT,"preserve custom binds")
	controls.restore(ConfigFile.new(),false)
	var offers := 0
	seed(791)
	for i in 1000:
		p.roll()
		if p.offer==p.CYBER:
			offers += 1
	check(offers>85 and offers<155,"random vending frequency")
	game.station.set_doors(127)
	p.position = game.Station.STATIONS[2]+Vector3.BACK*1.95
	p.points = 1750
	p.buy(1)
	p.mods[1] = [p.Mod.DAMAGE]
	var saved = [p.slot,p.guns.duplicate(),p.magazines.duplicate(),p.mods.duplicate(true)]
	p.offer = p.CYBER
	p.buttons = game.USE
	game.handle_gun(p,0.016)
	check(p.grenades==-1 and p.points==950,"requires power")
	game.station.set_power(true)
	p.points = 949
	game.handle_gun(p,0.016)
	check(p.grenades==-1 and p.points==949,"requires 950 points")
	p.points = 950
	game.view.update_display(p,0.016)
	check("Cyber Grenades" in game.view.prompt.text and not "Replace" in game.view.prompt.text and game.station.outfitter.offered==p.CYBER,"equipment preview")
	game.handle_gun(p,0.016)
	check(p.points==0 and p.grenades==2 and [p.slot,p.guns,p.magazines,p.mods]==saved,"purchase preserves guns")
	for i in 100:
		p.roll()
		check(p.offer!=p.CYBER,"no duplicate equipment")
	game.add_player(2)
	var ally = game.players[2]
	p.position = Vector3(0,0.04,3)
	ally.position = Vector3(1,0,0)
	p.rotation.y = 0
	p.pitch = -0.18
	p.infinite_time = 30
	for i in 2:
		var alien = game.spawn_at(Vector3(i,0,-0.5),true)
		alien.hp = 120
		game.infected[91+i] = alien
	await physics_frame
	await physics_frame
	p.buttons = p.THROW
	game.handle_gun(p,0.016)
	check(p.grenades==1 and game.cyber.flights.size()==1,"consume one despite Infinite Ammo")
	for i in 100:
		game.cyber.advance(game,0.016)
	check(p.kills==2 and game.infected.is_empty() and p.hp==100 and ally.hp==100,"alien-only splash and kill credit")
	var cover = game.station.block(Vector3(0,1,1),Vector3(2,2,0.18),Color.WHITE)
	var protected_alien = game.spawn_at(Vector3(0,0,2),true)
	protected_alien.hp = 120
	game.infected[97] = protected_alien
	await physics_frame
	await physics_frame
	game.cyber.damage(game,p,Vector3(0,1,0))
	check(protected_alien.hp==120,"solid cover blocks splash")
	cover.queue_free()
	game.infected.erase(97)
	protected_alien.queue_free()
	p.down(45)
	p.bleed_out()
	game.next_wave()
	check(p.grenades==1 and p.guns==[0,-1],"survive death and respawn")
	p.buttons = p.THROW
	game.handle_gun(p,1.0)
	game.handle_gun(p,1.0)
	check(p.grenades==0 and game.cyber.flights.size()==1,"empty slot cannot throw")
	game.spawn_drop(game.Pickup.MAX_AMMO,ally.position)
	game.advance_drops(0.01)
	check(p.grenades==2 and ally.grenades==-1,"squad refill only for owners")
	game.leave()
	game.begin("solo")
	check(game.players[1].grenades==-1 and game.cyber.flights.is_empty(),"fresh run resets equipment")
	game.leave()
	game.feedback.menu_music.stop()
	game.feedback.map_music.stop()
	game.queue_free()
	await create_timer(0.3).timeout
	print("Cyber failures: ",failures)
	quit(1 if failures else 0)
