extends SceneTree

var failures := 0

func check(ok: bool,label: String):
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
	check(p.magazines==[12,0] and p.reserves==[60,0],"starter ammunition")
	p.buttons = game.SWITCH
	game.handle_gun(p,0.016)
	check(p.slot==0 and p.guns==[0,-1],"empty slot cannot be selected")
	game.station.set_doors(15)
	game.station.set_power(true)
	p.position = game.Station.STATIONS[2]+Vector3.BACK
	p.points = 950*10+949
	p.offer = 4
	p.quality = 3
	p.buttons = game.USE
	game.handle_gun(p,0.016)
	check(p.guns==[0,4] and p.slot==1 and p.tier==3,"first gun fills free slot")
	p.buttons = game.FIRE
	game.handle_gun(p,0.3)
	var saved_ammo: int = p.GUNS[4][2]-1
	check(p.magazines==[12,saved_ammo],"fire equipped weapon")
	p.buttons = game.RELOAD
	game.handle_gun(p,0.016)
	check(p.reload_time>0,"partial magazine can reload")
	p.buttons = game.SWITCH
	game.handle_gun(p,0.016)
	check(p.slot==0 and p.reload_time==0 and p.reserves==[60,42],"switch cancels reload without spending reserve")
	p.reserves[1] = 17
	p.buttons = game.USE
	for i in 9:
		if i==8:
			p.offer = 3 # Leave the wall carbine unowned for the next purchase.
		var previous: int = p.offer
		var rarity: int = p.quality
		game.handle_gun(p,0.016)
		check(p.weapon==previous and p.tier==rarity and p.offer!=previous,"immediate fresh offer")
		check(p.slot==0 and p.magazines==[p.GUNS[previous][2],saved_ammo],"replacement preserves holstered magazine")
		check(p.reserves==[p.max_reserve(),17],"only purchased gun receives fresh reserve")
		check(p.guns[1]==4 and p.tiers[1]==3,"holstered weapon and rarity preserved")
	check(p.points==949,"ten purchases in one round at 950 each")
	var before = p.pack().duplicate(true)
	game.handle_gun(p,0.016)
	check(p.points==949 and p.offer==before[9] and p.quality==before[10] and p.guns==before[6],"insufficient funds keep offer and inventory")
	p.points = 650
	p.position = game.Station.STATIONS[0]+Vector3.BACK
	game.handle_gun(p,0.016)
	check(p.guns==[1,4] and p.tiers==[0,3] and p.points==0,"wall gun replaces selected slot")
	p.buttons = game.FIRE
	game.handle_gun(p,0.3)
	check(p.magazines==[p.GUNS[1][2]-1,saved_ammo],"slot one uses correct ammo with a non-pistol")
	p.buttons = game.SWITCH
	game.handle_gun(p,0.016)
	check(p.weapon==4 and p.tier==3 and p.magazines[p.slot]==saved_ammo,"swap back preserves state")
	p.buttons = game.RELOAD
	game.handle_gun(p,0.016)
	game.handle_gun(p,2.0)
	check(p.magazines[1]==14 and p.reserves[1]==16,"top-up transfers only missing round")
	p.magazines[1] = 0
	p.reserves[1] = 2
	p.buttons = 0
	game.handle_gun(p,0.016)
	check(p.reload_time>0 and p.magazines[1]==0 and p.reserves[1]==2,"automatic reload starts")
	game.handle_gun(p,2.0)
	check(p.magazines[1]==2 and p.reserves[1]==0,"last partial reload")
	p.buttons = game.FIRE
	var count: int = p.shots
	for i in 4:
		game.handle_gun(p,0.4)
	p.buttons = game.RELOAD
	game.handle_gun(p,0.016)
	check(p.magazines[1]==0 and p.shots==count+2 and p.reload_time==0,"empty gun cannot fire or reload")
	game.next_wave()
	check(p.magazines[1]==0 and p.reserves[1]==0,"round start does not refill")
	p.points = 249
	check(not p.refill() and p.points==249 and p.reserves[1]==0,"cannot afford refill")
	p.points = 500
	check(p.refill() and p.points==250 and p.magazines[1]==0 and p.reserves==[160,42],"paid reserve refill leaves magazine empty")
	check(not p.refill() and p.points==250,"no charge when full")
	var replica = game.spawn_at(Vector3.ZERO,false)
	replica.unpack(bytes_to_var(var_to_bytes(p.pack())))
	check(replica.slot==p.slot and replica.guns==p.guns and replica.tiers==p.tiers and replica.magazines==p.magazines and replica.reserves==p.reserves,"loadout snapshot")
	check(replica.offer==p.offer and replica.quality==p.quality and replica.shots==p.shots,"offer and shot snapshot")
	replica.free()
	# A matching wall gun refills a holstered weapon without replacing the active one.
	p.points = 1000
	p.tiers[0] = 4
	p.reserves[0] = 21
	p.magazines[1] = 1
	p.buttons = game.USE
	check(p.wall_slot(0)==0 and p.wall_slot(1)==-1 and p.wall_slot(2)==-1,"identify only owned wall guns")
	game.handle_gun(p,0.016)
	check(p.points==750 and p.slot==1 and p.reserves==[160,42],"wall refills holstered gun")
	check(p.guns==[1,4] and p.tiers==[4,3] and p.magazines==[31,1],"wall preserves both guns, rarities and magazines")
	game.handle_gun(p,0.016)
	check(p.points==750 and p.slot==1 and p.guns==[1,4],"no charge or replacement at full reserve")
	p.offer = 1
	p.quality = 2
	p.points = 1200
	p.buy(2)
	p.reserves = [0,0]
	check(p.wall_slot(0)==1,"prefer equipped if carrying duplicate guns")
	game.handle_gun(p,0.016)
	check(p.points==0 and p.tiers==[4,2] and p.reserves==[0,160],"refill only selected copy")
	game.leave()
	print("Loadout failures: ",failures)
	quit(1 if failures else 0)
