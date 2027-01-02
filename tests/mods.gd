extends SceneTree

const Actor = preload("res://actor.gd")
var failures := 0

func check(ok: bool, title: String):
	if not ok:
		printerr("FAIL ",title)
		failures += 1

func _initialize():
	run.call_deferred()

func run():
	var game = load("res://main.tscn").instantiate()
	root.add_child(game)
	game.begin("solo")
	game.set_physics_process(false)
	var p: Actor = game.players[1]
	await physics_frame
	# Test acquisition on partial magazines, including the starter.
	seed(711)
	var seen := {}
	for gun in Actor.GUNS.size():
		p.guns[0] = gun
		for attempt in 8:
			p.mods[0] = []
			p.magazines[0] = 3
			p.reserves[0] = 7
			for price in [2500,3500,4500]:
				p.points = price-1
				check(p.mod_price()==price and not p.modify_weapon() and p.points==price-1,"short on points")
				p.points += 1
				check(p.modify_weapon() and p.points==0,"correct upgrade charge")
				var newest: int = p.mods[0].back()
				seen[newest] = true
				check(p.mods[0].count(newest)==1,"no duplicates")
				check(p.magazines[0]==3+p.max_magazine()-Actor.GUNS[gun][2],"only fill extra magazine space")
				check(p.reserves[0]==7+p.max_reserve()-Actor.GUNS[gun][6],"only fill extra reserves")
			p.points = 7499
			check(p.mod_price()==7500 and not p.modify_weapon() and p.points==7499,"evolution cost")
			p.points += 1
			check(p.modify_weapon() and p.points==0 and p.is_evolved(),"evolution purchased")
			p.points = 10000
			check(not p.modify_weapon() and p.points==10000 and p.mods[0].size()==3,"cap does not charge")
			p.evolved[0] = false
	check(seen.size()==5,"all five mods available")
	p.guns = [1,2]
	p.mods = [[Actor.Mod.MAGAZINE,Actor.Mod.RESERVE,Actor.Mod.RELOAD],[Actor.Mod.DAMAGE,Actor.Mod.RATE]]
	p.refill_loadout()
	check(p.magazines==[45,8] and p.reserves==[240,32],"Max Ammo uses modified limits")
	p.magazines[0] = 2
	p.buttons = game.RELOAD
	game.handle_gun(p,0.01)
	check(is_equal_approx(p.reload_time,1.2),"reload duration reduced by 25 percent")
	game.handle_gun(p,1.25)
	check(p.magazines[0]==45 and p.reserves[0]==197,"reload transfer")
	p.swap_guns()
	p.buy(0)
	check(p.points==9750 and p.reserves==[240,32] and p.mods[0].size()==3,"wall refill on holstered gun")
	p.buttons = game.FIRE
	game.handle_gun(p,0.3)
	check(is_equal_approx(p.cooldown,0.68/1.2),"20 percent more shots per second")
	check(game.bolts.get_child_count()==8 and is_equal_approx(game.bolts.get_child(-1).damage,41.6),"damage boost applies to every pellet")
	var replica = game.spawn_at(Vector3.ZERO,false)
	check(p.collision_mask==9 and replica.collision_mask==9,"pressure barrier active for both players")
	p.suited = true
	replica.unpack(bytes_to_var(var_to_bytes(p.pack())))
	check(replica.suited and replica.collision_mask==1,"replicate suit and barrier access")
	check(replica.mods==p.mods and replica.max_magazine(0)==45 and replica.max_reserve(0)==240,"replicate both mod lists")
	replica.queue_free()
	p.down(game.BLEED_SECONDS)
	p.stand_up(75)
	game.next_wave()
	check(p.mods[1].size()==2 and p.mods[0].size()==3,"preserve after revive and round transition")
	p.offer = 1
	p.buy(2)
	check(p.guns==[1,1] and p.mods[1].is_empty() and p.max_magazine()==32 and p.max_magazine(0)==45,"same model retains independent copies")
	p.sword_time = 1.0
	check(not p.modify_weapon(),"avoid hidden purchase while holding sword")
	p.down(game.BLEED_SECONDS)
	p.bleed_out()
	check(p.mods==[[],[]] and p.max_magazine()==12,"bleed-out clears both copies")
	p.stand_up(100)
	check(p.suited and p.collision_mask==1,"suit persists through death")
	p.points = 2500
	game.station.set_doors(127)
	p.position = Vector3(29.5,0,14)
	p.buttons = game.USE
	game.view.update_display(p,0.01)
	check("Random mod" in game.view.prompt.text and "2500" in game.view.prompt.text,"bench interaction and price")
	game.handle_gun(p,0.016)
	check(p.mods[0].size()==1 and p.points==0,"bench modifies starter")
	game.view.update_display(p,0.01)
	check(Actor.MOD_TAGS[p.mods[0][0]] in game.view.ammo.text,"equipped mods in HUD")
	check(Actor.MOD_DETAILS[p.mods[0][0]] in game.view.bonus.text,"purchase benefit notice")
	check("3500" in game.view.prompt.text,"bench updates price")
	p.points = 8000
	game.handle_gun(p,0.016)
	game.handle_gun(p,0.016)
	game.view.update_display(p,0.01)
	check("Supernova" in game.view.prompt.text and "7500" in game.view.prompt.text and p.points==0,"bench shows cap")
	game.leave()
	game.feedback.menu_music.stop()
	game.feedback.map_music.stop()
	await process_frame
	game.queue_free()
	await create_timer(0.25).timeout
	print("Mod failures: ",failures)
	quit(1 if failures else 0)
