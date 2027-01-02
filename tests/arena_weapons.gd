extends SceneTree

func _initialize():
	run.call_deferred()

func run():
	var g = load("res://main.tscn").instantiate()
	root.add_child(g)
	g.begin("solo","",true)
	g.set_physics_process(false)
	g.countdown = 0
	var p = g.players[1]
	var rival = g.players[2]
	var bystander = g.players[3]
	p.position = Vector3(0,0.04,2)
	rival.position = Vector3(0,0.04,0.9)
	await physics_frame
	for i in 3:
		g.knife_contact(p)
		assert(rival.hp==75-25*i and not rival.dead)
	g.knife_contact(p)
	assert(rival.dead and p.weapon==0 and p.kills==1)
	g.equip_stage(p,7)
	for stage in range(7,11):
		g.arena_spawn(rival)
		rival.position = Vector3(0,0.04,-2)
		bystander.position = Vector3(1.3,0.04,-1.6)
		p.cooldown = 0
		# Aim at the torso. Every stage must now need a follow-up body shot.
		p.pitch = -0.10
		await physics_frame
		g.view.update_display(p,0.1)
		assert(g.view.current==stage)
		var initial_shots = p.shots
		var checked_first := false
		for step in 300:
			p.buttons = g.FIRE
			g.handle_gun(p,1.0/60.0)
			g.advance_bolts(1.0/60.0)
			rival.recover_health(1.0/60.0)
			if not checked_first and rival.hp<100:
				assert(not rival.dead and p.weapon==stage)
				if stage==g.Actor.CANNON:
					assert(p.reload_time>2.8 and p.magazines[0]==0)
					assert(bystander.hp<100 and not bystander.dead)
					bystander.position = Vector3(22,0.1,16)
				checked_first = true
			if rival.dead:
				break
		assert(checked_first and p.shots-initial_shots>=2)
		assert(rival.dead and p.weapon==stage+1)
	g.arena_spawn(rival)
	rival.position = Vector3(0,0.04,0)
	await physics_frame
	g.view.update_display(p,0.1)
	assert(g.view.knife.arena_sword.visible and g.view.weapon==null)
	g.knife_contact(p)
	assert(rival.hp==50 and not g.finished)
	g.knife_contact(p)
	assert(g.finished and g.final_scores[0][6]==12)
	print("PASS knife, stages 8–12, blast, sword and victory")
	g.leave()
	g.queue_free()
	await create_timer(0.6).timeout
	quit()
