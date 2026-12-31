extends SceneTree

const Station = preload("res://station.gd")
var errors := 0
func check(ok: bool,message: String):
	if not ok:
		printerr("FAIL: "+message)
		errors += 1

func _initialize():
	run.call_deferred()

func run():
	var game = load("res://main.tscn").instantiate()
	root.add_child(game)
	game.begin("solo")
	await physics_frame
	await physics_frame
	var p = game.players[1]
	check(p.weapon==0 and p.points==0,"starting kit")
	var nav = game.get_world_3d().navigation_map
	for i in 12:
		await physics_frame
	print("polys ",game.get_node("Station").navigation_mesh.get_polygon_count()," iter ",NavigationServer3D.map_get_iteration_id(nav))
	check(not game.station.accessible(Station.STATIONS[2]),"machine behind lock")
	check(game.station.accessible(Station.STATIONS[0]),"first wall buy available")
	p.position = Vector3(0,0.01,-4)
	for i in 65:
		p.move = Vector2.UP
		p.walk(1.0/60)
	check(p.position.z> -6,"sealed bulkhead blocks player")
	p.buttons = 8
	p.points = 749
	game.handle_gun(p,0.017)
	check(game.station.opened==0 and p.points==749,"door requires full payment")
	p.points = 750
	game.handle_gun(p,0.017)
	check(game.station.opened==1 and p.points==0,"door purchase")
	game.station.advance(1.3)
	for i in 60:
		p.walk(1.0/60)
	check(p.position.z< -6,"open passage")
	game.station.set_doors(31)
	game.station.advance(1.3)
	check(game.station.accessible(Station.STATIONS[2]),"machine accessible")
	for from in Station.VENTS:
		for to in Station.STATIONS+Station.STARTS:
			var path = NavigationServer3D.map_get_path(nav,from,to,true)
			check(path.size()>0 and path[-1].distance_to(to)<1.1,str(from," -> ",to))
	for side in [-1,1]:
		p.position = Vector3(10.5*side,0.05,-8)
		for i in 151:
			p.move = Vector2.UP
			p.walk(1.0/60)
		check(p.position.y>3.95 and p.position.z < -15.0,"upstairs "+str(p.position))
		for i in 164:
			p.move = Vector2.DOWN
			p.walk(1.0/60)
		check(absf(p.position.y)<0.2,"downstairs "+str(p.position))
	p.points = 0
	p.buy(0)
	check(p.weapon==0 and p.points==0,"cannot overspend")
	p.points = 2600
	p.buy(0)
	check(p.weapon==1 and p.points==1950,"carbine")
	p.buy(1)
	check(p.weapon==2 and p.points==1150,"shotgun")
	p.offer = 3 # Exercise the gun path independently of equipment offers.
	var item = p.offer
	p.buy(2)
	check(p.weapon==item and p.points==200 and p.offer!=item,"vending machine")
	p.points = 950
	p.offer = 4
	var next_item = p.offer
	p.buy(2)
	check(p.points==0 and p.weapon==next_item,"same-round repurchase")
	p.buttons = 16
	game.handle_gun(p,0.01)
	check(p.weapon==0,"swap back to pistol")
	game.add_player(2)
	var ally = game.players[2]
	ally.position = p.position+Vector3.RIGHT*0.6
	ally.down(game.BLEED_SECONDS)
	p.buttons = game.REPAIR
	game.advance_revives(game.REVIVE_SECONDS,[p])
	p.buttons = 0
	check(ally.hp==75,"revive")
	game.countdown = 0
	game.remaining = 0
	game.simulate(0.016)
	check(game.wave==2 and p.offer>0 and game.remaining==12,"next round and restock")
	game.remove_player(2)
	p.position = Station.STARTS[0]
	p.move = Vector2.ZERO
	game.countdown = 150
	for point in Station.VENTS:
		var z = game.spawn_at(point,true)
		for i in 2500:
			game.chase(z,[p],1.0/60)
			if p.hp<100:
				break
		check(p.hp<100,"enemy from "+str(point)+" stuck at "+str(z.position))
		p.hp = 100
		z.free()
	print("Mechanics failures: ",errors)
	game.leave()
	game.feedback.menu_music.stop()
	game.feedback.map_music.stop()
	await create_timer(0.25).timeout
	game.queue_free()
	await create_timer(0.25).timeout
	quit(1 if errors else 0)
