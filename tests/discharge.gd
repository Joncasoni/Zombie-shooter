extends SceneTree

func _initialize():
	run.call_deferred()

func run():
	var scene = preload("res://tests/preview_discharge.tscn").instantiate()
	root.add_child(scene)
	scene.set_physics_process(false)
	var game = scene.game
	var player = scene.player
	var view = game.view
	await physics_frame
	for gun in 11:
		scene.select_stage(gun)
		var ammo: int = player.magazines[0]
		var spec: Array = game.Actor.WEAPONS[gun]
		scene.fire()
		view.update_display(player,0.016)
		assert(view.plume.visible and view.plume.get_parent()==view.weapon)
		var hip_width: float = view.plume.scale.x
		view.aiming = true
		view.update_display(player,0.0)
		assert(view.plume.scale.x<hip_width)
		view.aiming = false
		assert(view.flash.light_energy>0 and view.plume.position.z< -0.4)
		assert(game.bolts.get_child_count()==spec[5])
		var lit := 0
		for bolt in game.bolts.get_children():
			if bolt.light: lit += 1
			assert(bolt.damage==spec[1] and bolt.weapon_id==gun)
		assert(lit==1)
		var shot = game.bolts.get_child(0)
		var hit := false
		var moving := false
		for step in 120:
			var contact: Dictionary = shot.step(0.01)
			if shot.wake.visible:
				moving = true
				assert(shot.wake.global_transform.is_finite() and shot.wake.scale.z>0)
			if not contact.is_empty():
				hit = true
				assert(shot.faded and not shot.wake.visible)
				assert(shot.sparks.global_basis.z.normalized().dot(contact.normal)< -0.99)
				assert(shot.wave.visible)
				shot.step(0.5)
				assert(shot.is_queued_for_deletion())
				break
		assert(hit and moving)
		assert(player.magazines[0]==ammo)
		view.update_display(player,0.18)
		assert(not view.plume.visible and view.flash.light_energy==0)
		for bolt in game.bolts.get_children(): bolt.free()
	scene.select_stage(0)
	game.leave()
	scene.queue_free()
	await create_timer(0.5).timeout
	print("PASS 11 ranged stages, impact orientation, bounded lights and cleanup")
	quit()
