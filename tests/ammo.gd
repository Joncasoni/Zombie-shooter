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
	p.reserves[0] = 3
	p.buttons = g.USE
	p.position = g.Station.AMMO+Vector3.FORWARD
	g.handle_gun(p,0.016)
	check(p.points==2000,"no access through wall")
	p.position = g.Station.AMMO+Vector3.BACK
	g.handle_gun(p,0.016)
	check(p.points==1750 and p.reserves[0]==60,"terminal refill")
	g.handle_gun(p,0.016)
	check(p.points==1750,"no charge for full reserve")
	p.position = g.Station.STATIONS[0]+Vector3.BACK
	g.handle_gun(p,0.016)
	check(p.points==1100 and p.weapon==1,"wall purchase")
	p.reserves[1] = 4
	p.swap_guns()
	g.view.update_display(p,0.016)
	check("ammo" in g.view.prompt.text and "250" in g.view.prompt.text,"show ammo prompt for holstered weapon")
	g.handle_gun(p,0.016)
	check(p.points==850 and p.weapon==0 and p.reserves[1]==160,"holstered wall refill")
	g.leave()
	print("Terminal failures: ",failures)
	quit(1 if failures else 0)
