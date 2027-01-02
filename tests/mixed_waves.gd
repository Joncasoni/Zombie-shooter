extends SceneTree

const Match = preload("res://match.gd")
const Species = preload("res://actor.gd").Species
var failures := 0

func check(ok: bool, reason: String):
	if not ok:
		if failures<10:
			printerr("FAIL ",reason)
		failures += 1

func _initialize():
	run.call_deferred()

func run():
	for squad in range(1,5):
		for number in range(1,1001):
			var total := 4+2*squad+(number-1)*(2+squad)
			var slots := Match.plan_mixed_wave(number,squad,total)
			var plain := number<6 or number%5==0 or number%10 in [1,7]
			check(slots.is_empty()==plain,"protected round %d"%number)
			check(slots.size()<=5,"bounded special count")
			var previous := 0
			for slot in slots:
				check(slot-previous>=6 and total-slot>=6,"Hunter spacing")
				check(slots[slot] in [Species.SIPHON,Species.WARDEN],"regular variants only")
				previous = slot
	check(Match.plan_mixed_wave(12,4,78).size()==3,"larger squads")
	check(Match.plan_mixed_wave(42,1,129).size()==5,"late solo cap")
	var game = load("res://main.tscn").instantiate()
	root.add_child(game)
	game.begin("solo")
	game.set_physics_process(false)
	var p = game.players[1]
	for number in [6,7,8,9,11,12,13,17]:
		game.wave = number-1
		game.next_wave()
		var total: int = game.remaining
		var actual := []
		game.spawn_delay = 3600
		for order in range(1,total+1):
			game.remaining -= 1
			game.seals[0] = 1
			game.pressure[0] = 0.01
			game.breaches(.02,[p])
			check(game.infected.is_empty() and game.wave_spawned==order-1,"seal delay")
			game.breaches(.63,[p])
			var z = game.infected[game.serial]
			var base: int = 120+9*(number-1)
			if z.species!=Species.HUNTER:
				actual.append(z.species)
				check(z.hp==roundi(base*(2.2 if z.species==Species.WARDEN else 1.45)),"variant HP")
			else:
				check(z.hp==base,"Hunter HP")
			game.infected.erase(game.serial)
			z.free()
		var expected := []
		match number:
			6,9: expected = [Species.SIPHON]
			8: expected = [Species.WARDEN]
			12: expected = [Species.SIPHON,Species.WARDEN]
			13: expected = [Species.WARDEN,Species.SIPHON]
		check(actual==expected and game.round_cleared(),"composition %d"%number)
	game.leave()
	game.queue_free()
	await create_timer(.5).timeout
	print("Mixed wave failures: ",failures)
	quit(int(failures>0))
