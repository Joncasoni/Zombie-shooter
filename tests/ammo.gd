extends SceneTree

var failures := 0

func check(ok: bool, label: String):
	if not ok:
		failures += 1
		printerr("FAIL ",label)

func _initialize():
	run.call_deferred()

func run():
	var g = load("res://main.tscn").instantiate()
	root.add_child(g)
	g.begin("solo")
	await physics_frame
	var p = g.players[1]
	p.points = 2000
	p.reserves[0] = 0
	p.magazines[0] = 0
	p.buttons = g.USE
	p.position = Vector3(4.25,0,-4.48)
	g.handle_gun(p,0.016)
	g.view.update_display(p,0.016)
	check(p.points==2000 and p.reserves[0]==0,"no ammo sale at former terminal")
	check(g.view.prompt.text.is_empty() and "OUT OF AMMO" in g.view.ammo.text,"no stale terminal prompt")
	p.position = g.Station.STATIONS[0]+Vector3.BACK
	g.handle_gun(p,0.016)
	check(p.points==1350 and p.weapon==1,"wall purchase")
	p.reserves[1] = 4
	p.swap_guns()
	g.view.update_display(p,0.016)
	check("ammo" in g.view.prompt.text and "250" in g.view.prompt.text,"show ammo prompt for holstered weapon")
	p.points = 249
	g.handle_gun(p,0.016)
	check(p.points==249 and p.reserves==[0,4],"insufficient funds")
	p.points = 500
	g.handle_gun(p,0.016)
	check(p.reserves[0]==0 and p.magazines[0]==0,"no pistol refill with a wall purchase")
	check(p.points==250 and p.weapon==0 and p.reserves[1]==160,"holstered wall refill")
	g.handle_gun(p,0.016)
	check(p.points==250 and p.reserves==[0,160],"no charge for a full reserve")
	p.reserves[1] = 1
	g.view.update_display(p,0.016)
	check(g.station.ammo_signs.size()==2 and "350" in g.station.ammo_signs[1].text,"second wall shows personal price")
	check("350 PTS" in g.view.prompt.text,"next price shown, full and failed attempts do not increase cost")
	p.points = 349
	p.buy(0)
	check(p.points==349 and p.refills==1,"second purchase rejects stale price")
	p.points = 350
	p.buy(0)
	check(p.points==0 and p.refill_price()==450,"second refill")
	g.next_wave()
	p.points = 1250
	p.buy(1)
	p.reserves[p.slot] = 0
	p.buy(1)
	check(p.points==0 and p.refill_price()==550,"price follows player across rounds and walls")
	g.add_player(2)
	check(g.players[2].refill_price()==250,"teammate has independent pricing")
	var showroom = g.station.outfitter
	check(not showroom.live.visible and not g.station.emitter.visible,"powered displays start offline")
	g.station.set_power(true)
	for gun in range(1,8):
		p.offer = gun
		g.players[2].offer = 1 if gun==7 else 7
		g.view.update_display(p,0.05)
		g.station.advance(0.05)
		check(showroom.offered==gun and p.GUNS[gun][0].to_upper() in showroom.readout.text,"personal vending preview %d"%gun)
		check(showroom.display.mesh.get_surface_count()>0 and showroom.display.transform.is_finite(),"valid gun mesh %d"%gun)
	check(showroom.models.size()==7,"reuse baked models")
	check(g.station.emitter.visible and showroom.live.visible,"powered display active")
	g.station.set_power(false)
	check(not showroom.live.visible and not g.station.emitter.visible,"no preview after power reset")
	g.leave()
	print("Ammo failures: ",failures)
	g.feedback.menu_music.stop()
	g.feedback.map_music.stop()
	await create_timer(0.15).timeout
	g.queue_free()
	await create_timer(0.25).timeout
	quit(1 if failures else 0)
