extends SceneTree

const DT := 1.0/60.0
var game
var bot
var rival
var failures := 0

func check(ok: bool, label: String):
	if not ok:
		printerr("FAIL ",label)
		failures += 1

func _initialize():
	run.call_deferred()

func prepare(skill: int, distance := 1.3):
	game.arena_spawn(bot)
	game.arena_spawn(rival)
	game.equip_stage(bot,1)
	game.equip_stage(rival,4)
	bot.position = Vector3(0,0.04,distance)
	rival.position = Vector3(0,0.04,0)
	rival.rotation.y = PI
	bot.rotation.y = 0
	bot.pitch = 0
	bot.cooldown = 0
	var brain = game.ArenaBot.new(skill)
	brain.decide(game,bot)
	brain.reaction = 0
	brain.think = 0.1
	return brain

func run():
	seed(204)
	game = load("res://main.tscn").instantiate()
	root.add_child(game)
	game.begin("solo","",true)
	game.set_physics_process(false)
	game.countdown = 0
	bot = game.players[2]
	rival = game.players[1]
	game.players[3].dead = true
	game.players[4].dead = true
	await physics_frame
	var swings := 0
	for i in 100:
		var easy = prepare(0)
		easy.drive(game,bot,DT)
		if bot.buttons & bot.KNIFE:
			swings += 1
		easy.drive(game,bot,DT)
		check(not (bot.buttons & bot.KNIFE),"no repeated Easy roll")
	print("Easy swings per 100 encounters ",swings)
	check(swings>5 and swings<40,"Easy only knifes occasionally")

	var medium = prepare(1)
	bot.reload_time = 1.1
	medium.drive(game,bot,DT)
	check(bool(bot.buttons & bot.KNIFE),"interrupt a long reload")
	game.handle_gun(bot,DT)
	check(bot.reload_time==0 and bot.blade_time>0,"real knife swing")
	for tick in 40:
		medium.drive(game,bot,DT)
		game.handle_gun(bot,DT)
	check(rival.hp==75 and medium.knife_cooldown>0,"one strike before switching back")
	var finisher = prepare(1)
	rival.hp = 25
	finisher.drive(game,bot,DT)
	check(bool(bot.buttons & bot.KNIFE),"finish a wounded rival")
	var shooter = prepare(1)
	rival.hp = 4
	shooter.drive(game,bot,DT)
	check(bool(bot.buttons & game.FIRE),"take a gun kill for progression")

	var hard = prepare(2,2.8)
	rival.hp = 5
	var closer = game.players[3]
	closer.dead = false
	closer.hp = 5
	closer.position = Vector3(1,0.04,2.8)
	game.equip_stage(closer,2)
	hard.target = closer
	hard.decide(game,bot)
	check(hard.target==rival,"prefer wounded leader over closer rival")
	closer.dead = true
	hard.reaction = 0
	var old_kills = bot.kills
	for tick in 50:
		hard.drive(game,bot,DT)
		bot.walk(DT)
		game.handle_gun(bot,DT)
		if rival.dead:
			break
		await physics_frame
	check(rival.dead and rival.weapon==3 and bot.kills==old_kills+1 and bot.weapon==1,"rush and demote without advancing")

	var ambush = prepare(2,2.7)
	rival.rotation.y = 0
	ambush.drive(game,bot,DT)
	check(bool(bot.buttons & game.SPRINT),"ambush exposed leader")
	for tick in 34:
		ambush.drive(game,bot,DT)
	check(bool(bot.buttons & game.FIRE),"stop chasing an unreachable rival")
	var final = prepare(2)
	game.equip_stage(bot,bot.SWORD)
	final.drive(game,bot,DT)
	check(bool(bot.buttons & game.FIRE) and not (bot.buttons & bot.KNIFE),"preserve sword finish")
	game.leave()
	game.queue_free()
	await create_timer(0.5).timeout
	print("Bot knife failures: ",failures)
	quit(1 if failures else 0)
