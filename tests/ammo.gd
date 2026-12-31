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
	g.leave()
	print("Ammo failures: ",failures)
	g.queue_free()
	await create_timer(0.25).timeout
	quit(1 if failures else 0)
