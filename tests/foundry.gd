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
	await physics_frame
	await physics_frame
	var p = game.players[1]
	var station = game.station
	game.add_player(2)
	var ally = game.players[2]
	p.buttons = game.USE
	p.points = 5000
	p.position = Vector3(-22,0,-6.4)
	game.handle_gun(p,0.016)
	check(station.opened==0,"Garrison required")
	p.position = Vector3(-11,0,0)
	game.handle_gun(p,0.016)
	check(station.opened==4 and p.points==4250 and station.door_price()==1000,"Garrison and price")
	ally.position = Vector3(0,0,5)
	ally.buttons = game.USE
	ally.points = 999
	game.handle_gun(ally,0.016)
	check(station.opened==4 and ally.points==999,"shared price rejects underpayment")
	ally.points = 1000
	game.handle_gun(ally,0.016)
	check(station.opened==12 and ally.points==0,"second door")
	p.position = Vector3(-22,0,-6.4)
	game.view.update_display(p,0.016)
	check("1250" in game.view.prompt.text and "1250" in station.gates[4][0][1][5].text,"price signage and prompt")
	game.handle_gun(p,0.016)
	station.advance(1.3)
	check(station.opened==28 and p.points==3000 and station.door_price()==1500,"foundry gate")
	for i in 58:
		p.move = Vector2.UP
		p.walk(1.0/60)
	check(p.position.z< -8.5,"walk through Garrison into foundry")
	p.position = station.SHIELD_STATION+Vector3.BACK*1.75
	game.handle_gun(p,0.016)
	check(p.shield<0 and p.points==3000,"unpowered dispenser")
	ally.position = station.BREAKER+Vector3.FORWARD
	ally.rotation.y = PI
	ally.buttons = game.REPAIR
	game.handle_gun(ally,0.016)
	game.advance_breaker(0.8)
	check(station.powered,"teammate restores grid")
	p.points = 999
	game.handle_gun(p,0.016)
	check(p.shield<0 and p.points==999,"insufficient points")
	p.points = 2000
	game.handle_gun(p,0.016)
	game.handle_gun(p,0.016)
	check(p.shield==50 and p.points==1000 and ally.shield<0,"one purchase per player")
	p.take_hit(34)
	check(p.hp==100 and p.shield==16,"absorb damage")
	p.recharge(3.95)
	check(p.shield==16,"recharge delay")
	p.take_hit(34)
	check(p.hp==82 and p.shield==0,"overflow")
	p.recharge(4.5)
	check(p.shield==5,"restart countdown")
	p.recharge(10)
	check(p.shield==50,"cap")
	game.next_wave()
	check(p.shield==50,"shield survives next wave")
	game.leave()
	await physics_frame
	game.begin("solo")
	check(game.players[1].shield<0 and station.door_price()==750 and not station.powered,"new match reset")
	game.leave()
	game.feedback.menu_music.stop()
	game.feedback.map_music.stop()
	await create_timer(0.15).timeout
	game.queue_free()
	await create_timer(0.25).timeout
	print("Foundry failures: ",failures)
	quit(1 if failures else 0)
