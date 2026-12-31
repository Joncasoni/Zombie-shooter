extends SceneTree

var game
var enemy
var failures := 0

func check(ok: bool, label: String):
	if not ok:
		printerr("FAIL ",label)
		failures += 1

func _initialize():
	run.call_deferred()

func down(player):
	player.hp = 12
	player.shield = 10
	enemy.position = player.position + Vector3.FORWARD
	enemy.cooldown = 0
	game.chase(enemy,[player],0.016)
	if game.wave<=3:
		check(player.hp==12 and enemy.cooldown>enemy.STRIKE_INTERVAL,"early Hunter signals its attack")
		game.chase(enemy,[player],game.EARLY_WINDUP[game.wave-1]+0.001)
	check(player.hp==0 and not player.dead and player.bleed_left>0,"lethal hit starts bleed-out")
	check(player.shield<0,"going down removes shield ownership")

func advance(seconds: float):
	for i in ceili(seconds*20):
		game.simulate(0.05)

func run():
	game = load("res://main.tscn").instantiate()
	root.add_child(game)
	game.begin("solo")
	game.set_physics_process(false)
	game.add_player(2)
	game.waiting = false
	# Leave one pending spawn to control exactly when the survivors clear the round.
	check(game.BLEED_SECONDS==45 and game.REVIVE_SECONDS==3,"bleed-out and revive durations")
	game.countdown = 0
	game.remaining = 1
	game.spawn_delay = game.BLEED_SECONDS*3
	var rescuer = game.players[1]
	var guest = game.players[2]
	rescuer.position = Vector3(-2,0.05,4)
	guest.position = Vector3(-2,0.05,3)
	enemy = game.spawn_at(Vector3.ZERO,true)
	await physics_frame
	await physics_frame
	# Damage interrupts a partial heal and restarts the full delay.
	rescuer.take_hit(68)
	rescuer.recover_health(2.79)
	check(rescuer.hp==32,"no early healing")
	rescuer.recover_health(1.01)
	check(rescuer.hp==60,"28 HP after one second of healing")
	rescuer.take_hit(34)
	rescuer.recover_health(2.7)
	check(rescuer.hp==26,"another hit resets heal delay")
	rescuer.recover_health(5.0)
	check(rescuer.hp==100,"healing capped at full health")
	# Move the second player across the distance boundary while path is cached.
	enemy.position = Vector3(-2,0.05,0)
	guest.position = Vector3(-2,0.05,-5)
	game.chase(enemy,[rescuer,guest],0.016)
	check(enemy.prey_id==rescuer.get_instance_id(),"chases nearest player")
	enemy.path_time = 10
	guest.position = Vector3(-2,0.05,-2)
	game.chase(enemy,[rescuer,guest],0.016)
	check(enemy.prey_id==guest.get_instance_id() and enemy.path_time<1,"new closest teammate pulls aggro immediately")
	guest.down(game.BLEED_SECONDS)
	game.chase(enemy,[rescuer,guest],0.016)
	check(enemy.prey_id==rescuer.get_instance_id(),"ignore newly downed ally")
	guest.stand_up(100)
	guest.position = Vector3(-2,0.05,3)
	for kind in 3:
		var sample = game.spawn_at(Vector3.ZERO,true)
		sample.specialize(kind)
		game.infected[500+kind] = sample
		sample.animate(0.05,0)
		var neutral: Vector3 = sample.arms[1].rotation
		sample.cooldown = sample.STRIKE_INTERVAL
		sample.animate(0.05,0)
		check(sample.arms[1].rotation!=neutral,"attack pose")
		game.retire_alien(sample,500+kind)
		game.infected.erase(500+kind)
		check(sample.collision_layer==0 and not sample.collapse(0.2) and sample.collapse(1.3),"short nonblocking death animation")
	guest.points = 1900
	guest.offer = 4
	guest.buy(2)
	guest.offer = 7
	guest.swap_guns()
	guest.buy(2)
	guest.magazines = [13,5]
	guest.reserves = [21,8]
	down(guest)
	check(game.ally_near(rescuer)==guest,"teammate is revivable")
	rescuer.buttons = game.USE | game.REPAIR
	advance(game.REVIVE_SECONDS*0.5)
	check(guest.hp==0 and guest.revive_progress>0,"interact takes time")
	check(guest.bleed_left<game.BLEED_SECONDS and not game.finished,"squad still alive")
	var replica = game.spawn_at(Vector3.ZERO,false)
	replica.unpack(bytes_to_var(var_to_bytes(guest.pack())))
	check(not replica.dead and is_equal_approx(replica.bleed_left,guest.bleed_left) and is_equal_approx(replica.revive_progress,guest.revive_progress),"clients receive revive timers")
	rescuer.buttons = 0
	advance(0.15)
	check(guest.hp==0 and guest.revive_progress==0,"releasing interact cancels revive")
	check(rescuer.revives==0,"partial rescue gives no credit")
	rescuer.buttons = game.REPAIR
	advance(game.REVIVE_SECONDS+0.1)
	rescuer.buttons = 0
	check(guest.hp>0 and not guest.dead and guest.bleed_left<=0,"completed revive clears bleed-out")
	check(guest.guns==[7,4] and guest.magazines==[13,5] and guest.reserves==[21,8],"revive preserves both weapons and ammo")
	check(guest.shield<0,"revive does not restore shield")
	down(guest)
	advance(1.0)
	var remaining_time: float = guest.bleed_left
	game.remaining = 0
	game.simulate(0.05)
	check(game.wave==2 and guest.hp==0 and not guest.dead,"still down across round transition")
	check(guest.guns==[7,4] and guest.shield<0,"round transition preserves downed inventory")
	game.spawn_delay = game.BLEED_SECONDS*2
	advance(0.5)
	check(guest.bleed_left<remaining_time and guest.bleed_left>remaining_time-1.0,"bleed-out continues through intermission")
	advance(game.BLEED_SECONDS+0.1)
	check(guest.dead and guest.hp==0 and not game.finished,"bleed-out while another player survives")
	check(game.ally_near(rescuer)==null,"expired players cannot be revived")
	replica.unpack(bytes_to_var(var_to_bytes(guest.pack())))
	check(replica.dead,"clients see death")
	replica.queue_free()
	game.remaining = 0
	game.simulate(0.05)
	check(game.wave==3 and guest.hp>0 and not guest.dead,"survivor clears round and brings back guest")
	check(guest.slot==0 and guest.guns==[0,guest.EMPTY] and guest.shield<0,"pistol only on respawn")
	check(guest.magazines==[12,0] and guest.reserves==[60,0],"fresh starter ammunition")
	down(guest)
	down(rescuer)
	game.simulate(0.05)
	check(game.finished,"no standing players ends the run")
	check(game.view.results.visible and game.final_scores.size()==2,"two-player report")
	check(game.final_scores[0].slice(2)==[0,1,1,0],"rescuer receives one revive and one final down")
	check(game.final_scores[1].slice(2)==[0,0,4,1],"only bleed-out counts as death")
	game.remove_player(2)
	check(game.final_scores.size()==2,"report survives disconnection")
	game.view.results.leave.pressed.emit()
	check(not game.view.results.visible and game.final_scores.is_empty(),"return to menu clears results")
	game.begin("solo")
	var solo = game.players[1]
	check(solo.revives==0 and solo.kills==0 and solo.downs==0 and solo.deaths==0,"fresh run resets counters")
	solo.kills = 21
	solo.down(0)
	game.simulate(0.016)
	check(game.view.results.visible and game.final_scores.size()==1 and game.final_scores[0][2]==21,"solo result")
	enemy.queue_free()
	game.leave()
	game.feedback.menu_music.stop()
	game.feedback.map_music.stop()
	await create_timer(0.15).timeout
	game.queue_free()
	await create_timer(0.25).timeout
	print("Revive failures: ",failures)
	quit(1 if failures else 0)
