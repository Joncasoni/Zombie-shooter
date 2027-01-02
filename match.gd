extends Node3D

const Actor = preload("res://actor.gd")
const Station = preload("res://station.gd")
const Display = preload("res://display.gd")
const PORT := 24680
const FIRE := 1
const SPRINT := 2
const RELOAD := 4
const USE := 8
const BLEED_SECONDS := 45.0
const REVIVE_SECONDS := 3.0
const SWITCH := 16
const AIM := 32
const REPAIR := 64
const INPUT_MASK := FIRE|SPRINT|AIM|REPAIR|Actor.CROUCH
const EDGES := Actor.THROW|USE|SWITCH|RELOAD|Actor.JUMP|Actor.KNIFE
const Plasma = preload("res://plasma.gd")
@onready var station: Station = $Station
var bolts := Node3D.new()
var cyber := preload("res://cyber.gd").new()
var feedback := preload("res://feedback.gd").new()
var seals := []
var pressure := []
var rest := []

const Pickup = preload("res://pickup.gd")
const MAX_AMMO_INTERVAL := 5
const INFINITE_CHANCE := 0.02
const AMMO_SECONDS := 30.0
const SWORD_CHANCE := 0.02
const SWORD_SECONDS := 10.0
const SWORD_DAMAGE := 900
var drops := {}
var drop_serial := 0
var loot_rng := RandomNumberGenerator.new()

const ArenaBot = preload("res://arena_bot.gd")
var bots := {}
var gun_game := false
const ARENA_STARTS = [
	Vector3(-26,0.1,-17), Vector3(22,0.1,16), Vector3(-4,0.1,28),
	Vector3(4,4.1,-18), Vector3(-28,0.1,0), Vector3(28,0.1,0),
	Vector3(0,0.1,18), Vector3(-4,4.1,-18)
]
const RESPAWN_DELAY := 3.0

func equip_stage(p: Actor, stage: int):
	p.blade_time = 0
	p.guns[0] = stage
	p.magazines[0] = Actor.WEAPONS[p.weapon][2]
	p.reserves[0] = Actor.WEAPONS[p.weapon][6]
	p.reload_time = 0
	p.cooldown = 0.25

func arena_spawn(p: Actor):
	var best := -1.0
	for point: Vector3 in ARENA_STARTS:
		var nearest := INF
		for rival: Actor in players.values():
			if rival!=p and not rival.dead:
				nearest = minf(nearest,point.distance_squared_to(rival.position))
		if nearest>best:
			best = nearest
			p.position = point
	p.stand_up(100)
	p.suited = true
	p.velocity = Vector3.ZERO
	p.stamina = 4
	p.exhausted = false
	p.slide_left = 0
	p.buttons = 0
	equip_stage(p,p.weapon)

func launch_match():
	if gun_game and players.size()<2:
		return
	waiting = false
	if gun_game:
		countdown = 3
	else:
		next_wave()

func arena_hit(p: Actor, victim: Actor, bolt: Plasma, head: bool):
	if finished or waiting or countdown>0 or p.dead or p==victim or bolt.weapon_id!=p.weapon or not players.values().has(p):
		return
	arena_damage(p,victim,roundi(bolt.damage*(2.2 if head else 1.0)),false)

func arena_damage(p: Actor, victim: Actor, damage: int, demote: bool, source_stage := -1):
	if finished or waiting or countdown>0 or p.dead or victim.dead or victim==p:
		return
	victim.take_hit(damage)
	p.hit += 1
	if victim.hp>0:
		return
	victim.dead = true
	victim.deaths += 1
	victim.collision_layer = 0
	victim.bleed_left = RESPAWN_DELAY
	victim.reload_time = 0
	p.kills += 1
	victim.blade_time = 0
	if source_stage>=0 and p.weapon!=source_stage:
		return
	if demote:
		equip_stage(victim,maxi(0,victim.weapon-1))
	elif p.weapon==Actor.SWORD:
		end_run(p)
	else:
		equip_stage(p,p.weapon+1)

var evolutions := preload("res://evolution.gd").new()
var evolution_root := Node3D.new()

@rpc("authority","call_remote","unreliable",3)
func evolution_fx(gun: int, at: Vector3, end: Vector3):
	if active and not gun_game:
		preload("res://evo_fx.gd").burst(evolution_root,gun,at,end)

func reset_station():
	evolutions.clear()
	for effect in evolution_root.get_children():
		effect.queue_free()
	gun_game = false
	bots.clear()
	station.arena_layout(false)
	feedback.reset()
	cyber.reset()
	for item in drops.values():
		item.queue_free()
	drops.clear()
	station.set_doors(0)
	station.breaker.reset()
	station.set_power(false)
	seals.resize(Station.VENTS.size())
	pressure.resize(seals.size())
	rest.resize(seals.size())
	seals.fill(3)
	pressure.fill(0.0)
	rest.fill(0.0)
	station.show_vents(seals,pressure,0)
	for bolt in bolts.get_children():
		bolt.queue_free()


var players := {}
var infected := {}
var fallen: Array[Actor] = []
var death_vectors := {}
var impact_snapshots := 0
var traces: Array[Node3D] = []
const Ichor = preload("res://art/creatures/ichor.glb")
const Film = preload("res://art/creatures/film.gdshader")
const FLUIDS = [Color("ffac37"),Color("2aefcc"),Color("ff4383"),Color("b47aff"),Color("fc63ec")]
var active := false
var online := false
var wave := 0
var remaining := 0
var countdown := 0.0
var spawn_delay := 0.0
var serial := 0
var finished := false
var departed := []
var final_scores := []
var view: Display
var social := preload("res://social.gd").new()
var sequence := 0
var history := []
var waiting := false
var send_timer := 0.0
var input_age := {}

func _ready():
	add_child(evolution_root)
	add_child(social)
	add_child(bolts)
	add_child(cyber)
	add_child(feedback)
	feedback.setup(station)
	reset_station()
	view = Display.new()
	add_child(view)
	view.setup(self)
	feedback.set_in_map(false)
	multiplayer.peer_disconnected.connect(remove_player)
	multiplayer.connection_failed.connect(leave.bind("Connection failed. Check the address and UDP port."))
	multiplayer.server_disconnected.connect(func():
		if final_scores.is_empty():
			leave("Host disconnected."))
	multiplayer.connected_to_server.connect(func(): ready_to_play.rpc_id(1,social.name_tag if social.signed_in else ""))
	var args := OS.get_cmdline_user_args()
	if "--host" in args:
		begin("host","", "--gun-game" in args)
	elif "--join" in args and args.find("--join")+1 < args.size():
		begin("join",args[args.find("--join")+1])
	elif "--solo" in args:
		begin("solo")

func begin(mode: String, address := "", arena := false, difficulty := 1):
	if active or online:
		return
	online = mode != "solo"
	if online:
		multiplayer.server_relay = false
		var peer := ENetMultiplayerPeer.new()
		var error := peer.create_server(PORT,3) if mode=="host" else peer.create_client(address.strip_edges(),PORT)
		if error != OK:
			online = false
			view.menu(error_string(error))
			return
		multiplayer.multiplayer_peer = peer
		if mode == "join":
			view.menu("Connecting…")
			return
	gun_game = arena and mode!="join"
	if gun_game:
		station.arena_layout(true)
	add_player(1,social.name_tag if social.signed_in else "")
	active = true
	feedback.set_in_map(true)
	view.enter()
	waiting = online
	if not waiting:
		if gun_game:
			for i in 3:
				add_player(2+i)
				players[2+i].callsign = ["Vega","Echo","Nova"][i]
				bots[2+i] = ArenaBot.new(difficulty)
		launch_match()

func leave(reason := ""):
	reset_station()
	active = false
	feedback.set_in_map(false)
	online = false
	var old_peer := multiplayer.multiplayer_peer
	multiplayer.multiplayer_peer = OfflineMultiplayerPeer.new()
	if old_peer:
		old_peer.close()
	for group in [players,infected]:
		for actor in group.values():
			actor.queue_free()
		group.clear()
	for body in fallen:
		body.queue_free()
	fallen.clear()
	death_vectors.clear()
	impact_snapshots = 0
	for trace in traces:
		trace.queue_free()
	traces.clear()
	history.clear()
	waiting = false
	input_age.clear()
	sequence = 0
	wave = 0
	finished = false
	departed.clear()
	final_scores = []
	view.menu(reason)

@rpc("any_peer","call_remote","reliable")
func ready_to_play(tag: String):
	if multiplayer.is_server() and active and finished:
		multiplayer.multiplayer_peer.disconnect_peer(multiplayer.get_remote_sender_id())
		return
	if multiplayer.is_server() and active and players.size()<4:
		var id := multiplayer.get_remote_sender_id()
		if not players.has(id):
			add_player(id,tag)

func spawn_at(pos: Vector3, enemy: bool) -> Actor:
	var actor := Actor.new()
	actor.setup(enemy)
	if enemy:
		actor.contact = station.lighting.contact(actor)
	add_child(actor)
	actor.position = pos
	actor.target = pos
	return actor

func add_player(id: int, tag: String = ""):
	var location: Vector3 = Station.STARTS[players.size()]
	for point in Station.STARTS:
		var available := true
		for p in players.values():
			if p.position.distance_to(point)<0.85:
				available = false
		if available:
			location = point
			break
	var p := spawn_at(location,false)
	p.callsign = tag if social.valid_name(tag) else ("Host" if id==1 else "Player %d"%(players.size()+departed.size()+1))
	# Late joins share the squad's remaining time, never a fresh duration.
	if not players.is_empty():
		p.infinite_time = players.values()[0].infinite_time
	players[id] = p
	if gun_game:
		arena_spawn(p)
	p.roll()
	input_age[id] = 0.0
	if id == multiplayer.get_unique_id():
		p.model.hide()
		view.attach(p)
	print("Squad size: ",players.size())

func remove_player(id: int):
	if players.has(id):
		if active and not waiting and not finished and multiplayer.is_server():
			departed.append(score_row(id))
		players[id].queue_free()
		players.erase(id)
		input_age.erase(id)

var elite_budget := 0
var oracle_pending := false
var wave_spawned := 0
var mixed_slots: Dictionary[int,int] = {}

# Key the small plan by actual emergence order. Sealed vents can delay
# a breach after it has already been deducted from remaining.
static func plan_mixed_wave(number: int, squad: int, total: int) -> Dictionary[int,int]:
	var slots: Dictionary[int,int] = {}
	if number<6 or number%5==0 or number%10 in [1,7]:
		return slots
	# Introduce one threat at a time before the first Needleback rush.
	var count := 1
	if number>=12:
		count = mini(5,2+int((number-12)/10.0)+int(squad>=3))
	var warden_first := number%10 in [3,8]
	for index in count:
		var order := roundi((index+1)*total/float(count+1))
		var heavy := warden_first if index%2==0 else not warden_first
		slots[order] = Actor.Species.WARDEN if heavy else Actor.Species.SIPHON
	return slots

func needle_round() -> bool:
	return wave%20==10

func oracle_round() -> bool:
	return wave>0 and wave%20==0

func next_wave():
	wave += 1
	elite_budget = mini(6,players.size()+int(wave/10.0)) if wave%5==0 and not needle_round() and not oracle_round() else 0
	oracle_pending = oracle_round()
	countdown = 7 if wave>1 else 5
	remaining = 4+2*players.size()+(wave-1)*(2+players.size())
	wave_spawned = 0
	mixed_slots = plan_mixed_wave(wave,players.size(),remaining)
	spawn_delay = 0
	for id in players:
		var p: Actor = players[id]
		p.patches = 0
		if wave==2:
			# Count spent points toward the catch-up threshold as well.
			p.award(maxi(0,750-p.earned))
		elif wave>2:
			p.award(150)
		# A round boundary only brings back players who already bled out.
		if p.dead:
			p.position = Station.STARTS[players.keys().find(id)]
			p.velocity = Vector3.ZERO
			p.stand_up(100)
		elif p.hp>0:
			p.hp = 100
		p.stamina = 4.0
		p.roll()
	print("Wave ",wave," / ",remaining)

@rpc("any_peer","call_remote","reliable",4)
func action(flags: int):
	if not multiplayer.is_server() or not active or finished:
		return
	var p: Actor = players.get(multiplayer.get_remote_sender_id())
	if p and p.hp>0:
		p.buttons |= flags & EDGES

@rpc("any_peer","call_remote","unreliable_ordered",1)
func command(seq: int, motion: Vector2, yaw: float, look: float, flags: int):
	if not multiplayer.is_server() or not active:
		return
	var id := multiplayer.get_remote_sender_id()
	if not players.has(id) or not motion.is_finite() or not is_finite(yaw) or not is_finite(look):
		return
	var p: Actor = players[id]
	if seq <= p.last_action:
		return
	p.last_action = seq
	p.move = motion.limit_length()
	p.rotation.y = wrapf(yaw,-PI,PI)
	p.pitch = clampf(look,-1.4,1.4)
	p.buttons = (flags & INPUT_MASK) | (p.buttons & EDGES)
	input_age[id] = 0.0

func broadcast_state():
	if multiplayer.get_peers().is_empty():
		return
	var squad := {}
	var horde := {}
	for id in players:
		var p: Actor = players[id]
		# Optional host metadata precedes the fixed three-field footer.
		var packed := p.pack()
		if id==1 and not death_vectors.is_empty():
			packed.append(death_vectors)
		squad[id] = packed+[p.pitch,p.callsign,p.last_action]
	for id in infected:
		var z: Actor = infected[id]
		horde[id] = [z.position,z.rotation.y,z.species,maxf(z.cooldown,0.0),z.hp]
		if z.eclipse:
			horde[id].append_array([z.eclipse.phase,z.boss_max_hp])
		if z.entry_vent>=0:
			horde[id].append(Vector2i(z.entry_vent,roundi(z.entry_time*1000)))
	var loot := {}
	for id in drops:
		var item: Pickup = drops[id]
		loot[id] = [item.kind,item.position,item.life]
	# Compact the repeated actor fields before ENet packs the unreliable update.
	var state := var_to_bytes([squad,horde,wave,remaining,countdown,finished,waiting,station.opened,seals,pressure,station.powered,loot,station.breaker.owner_id,station.breaker.elapsed,gun_game])
	snapshot.rpc(state.compress(FileAccess.COMPRESSION_ZSTD),state.size())
	if impact_snapshots>0:
		impact_snapshots -= 1
		if impact_snapshots==0:
			death_vectors.clear()

@rpc("authority","call_remote","unreliable_ordered",2)
func snapshot(packet: PackedByteArray, size: int):
	if not final_scores.is_empty():
		return
	if size<=0 or size>65536:
		return
	var state = bytes_to_var(packet.decompress(size,FileAccess.COMPRESSION_ZSTD))
	if state is Array and state.size()==15:
		apply_state.callv(state)

func apply_state(squad: Dictionary, horde: Dictionary, round_id: int, left: int, wait: float, over: bool, lobby: bool, doors: int, plates: Array, hits: Array, power_on: bool, loot := {}, operator := 0, pull := 0.0, arena := false):
	var local := multiplayer.get_unique_id()
	if not squad.has(local):
		return
	if not active:
		active = true
		feedback.set_in_map(true)
		view.enter()
	if arena!=gun_game:
		gun_game = arena
		station.arena_layout(arena)
	wave = round_id
	remaining = left
	countdown = wait
	finished = over
	waiting = lobby
	station.set_doors(doors)
	station.set_power(power_on)
	station.breaker.owner_id = operator
	station.breaker.elapsed = pull
	seals = plates
	pressure = hits
	for id in drops.keys():
		if not loot.has(id):
			drops[id].queue_free()
			drops.erase(id)
	for id in loot:
		var data: Array = loot[id]
		if not drops.has(id):
			add_drop(id,data[0],data[1])
		drops[id].life = data[2]
	for id in players.keys():
		if not squad.has(id):
			remove_player(id)
	for id in squad:
		var data: Array = squad[id]
		if not players.has(id):
			add_player(id)
			players[id].position = data[0]
		var p: Actor = players[id]
		if gun_game and p.dead and data[2]>0:
			p.position = data[0]
			if id==local:
				history.clear()
		p.unpack(data)
		if id == local:
			while history.size() and history[0][0] <= data.back():
				history.pop_front()
			for entry in history:
				p.target += entry[1]
			var correction := p.target-p.position
			if correction.length()>0.9:
				p.position = p.target
			elif correction.length()>0.055:
				p.position += correction*0.32
		else:
			p.rotation.y = data[1]
			if data.size()>=42:
				p.pitch = data[-3]
				p.callsign = data[-2]
	var impacts := {}
	if squad.has(1) and squad[1].size()>=44 and squad[1][-4] is Dictionary:
		impacts = squad[1][-4]
	for id in infected.keys():
		if not horde.has(id):
			retire_alien(infected[id],id,impacts.get(id,Vector3.ZERO))
			infected.erase(id)
	for id in horde:
		var data: Array = horde[id]
		if not infected.has(id):
			infected[id] = spawn_at(data[0],true)
			infected[id].specialize(data[2])
			# Only initialise a new replica. Later snapshots must not restart the climb.
			if data.back() is Vector2i:
				start_entry(infected[id],data.back().x,data.back().y*0.001)
		infected[id].target = data[0]
		infected[id].rotation.y = data[1]
		infected[id].cooldown = data[3]
		infected[id].hp = data[4]
		if infected[id].eclipse:
			infected[id].eclipse.phase = data[5]
			infected[id].boss_max_hp = data[6]

func _physics_process(dt: float):
	if not active or not final_scores.is_empty():
		return
	if view.overlay.visible and not online:
		return
	var mine: Actor = players.get(multiplayer.get_unique_id())
	if not mine:
		return
	station.advance(dt)
	station.show_vents(seals,pressure,dt)
	if not finished:
		advance_bolts(dt)
		if multiplayer.is_server() and not gun_game:
			evolutions.advance(self,dt)
		cyber.advance(self,dt)
		if waiting and multiplayer.is_server() and not view.overlay.visible:
			if view.controls.down("launch"):
				launch_match()
		view.read(mine,dt)
		if not multiplayer.is_server():
			sequence += 1
			var actions := mine.buttons & EDGES
			if actions:
				action.rpc_id(1,actions)
			command.rpc_id(1,sequence,mine.move,mine.rotation.y,mine.pitch,mine.buttons & INPUT_MASK)
			var before := mine.position
			if not gun_game or (not mine.dead and not waiting and countdown<=0):
				mine.walk(dt)
			history.append([sequence,mine.position-before])
			if history.size()>120:
				history.pop_front()
		else:
			simulate(dt)
	if multiplayer.is_server() and online:
		send_timer -= dt
		if send_timer <= 0:
			send_timer = 0.05 if not finished else 0.4
			broadcast_state()
	var observer := view.perspective(mine)
	for group in [players,infected]:
		for a: Actor in group.values():
			var speed := a.velocity.length()
			if not multiplayer.is_server() and a != mine:
				speed = a.position.distance_to(a.target)*15
				a.position = a.position.lerp(a.target,minf(dt*15,1))
			if not a.enemy:
				a.model.visible = a!=observer and not a.dead
				if a.model.visible and a.weapon>=0 and a.weapon!=Actor.SWORD and a.held_model!=a.weapon:
					a.held_gun.mesh = station.outfitter.model(a.weapon)
					a.held_model = a.weapon
			a.animate(dt,speed)
	for i in range(fallen.size()-1,-1,-1):
		if fallen[i].collapse(dt):
			fallen[i].queue_free()
			fallen.remove_at(i)
	if not finished or feedback.last_vitals_changed(mine):
		feedback.tick(self,observer,dt)
	for item in drops.values():
		item.animate()
	view.update_display(observer,dt,observer!=mine)

func station_near(p: Actor) -> int:
	for i in 3:
		if not station.accessible(Station.STATIONS[i]):
			continue
		if p.position.distance_to(Station.STATIONS[i]) < 2.15:
			return i
	return -1

func ally_near(p: Actor) -> Actor:
	for b: Actor in players.values():
		if b.bleed_left>0 and b!=p and b.position.distance_to(p.position)<2.2 and clear_path(p,b):
			return b
	return null

# Count a single continuous hold per casualty, even with multiple helpers.
func advance_revives(dt: float, live: Array):
	for patient: Actor in players.values():
		if patient.bleed_left<=0:
			continue
		var helper := 0
		for teammate: Actor in live:
			if teammate.buttons & REPAIR and teammate.blade_time<=0 and ally_near(teammate)==patient:
				helper = players.find_key(teammate)
				if helper==patient.rescuer_id:
					break
		if helper!=patient.rescuer_id or helper==0:
			patient.revive_progress = 0
		patient.rescuer_id = helper
		if helper:
			patient.revive_progress += minf(dt,patient.bleed_left)
			if patient.revive_progress+0.00001>=REVIVE_SECONDS:
				players[helper].revives += 1
				patient.stand_up(75)
				continue
		patient.bleed_left -= dt
		if patient.bleed_left<=0.00001:
			patient.bleed_out()

func clear_path(a: Actor,b: Actor) -> bool:
	var q := PhysicsRayQueryParameters3D.create(a.position+Vector3.UP,b.position+Vector3.UP,1)
	return get_world_3d().direct_space_state.intersect_ray(q).is_empty()

func advance_breaker(dt: float):
	var lever := station.breaker
	if lever.owner_id==0:
		return
	var p: Actor = players.get(lever.owner_id)
	if not p or p.hp<=0 or not (p.buttons & REPAIR) or not station.facing_breaker(p) or p.slide_left>0:
		lever.owner_id = 0
		lever.elapsed = 0
		return
	lever.elapsed += dt
	if lever.elapsed>=lever.DURATION:
		station.set_power(true)
		lever.owner_id = 0
		lever.elapsed = 0

func score_row(id: int, winner: Actor = null) -> Array:
	var p: Actor = players[id]
	var row := [id,p.callsign,p.kills,p.revives,p.downs,p.deaths]
	if gun_game:
		row.append(p.weapon+int(p==winner))
	return row

func end_run(winner: Actor = null):
	if finished:
		return
	var rows := []
	for id in players:
		rows.append(score_row(id,winner))
	rows.append_array(departed)
	if online and multiplayer.get_peers().size()>0:
		show_results.rpc(wave,rows,gun_game)
	show_results(wave,rows,gun_game)

# A reliable, frozen report survives players leaving the lobby at different times.
@rpc("authority","call_remote","reliable")
func show_results(round_id: int, rows: Array, arena := false):
	if not final_scores.is_empty():
		return
	finished = true
	final_scores = rows
	view.show_results(round_id,rows,online or rows.size()>1,arena)

func simulate(dt: float):
	if gun_game:
		if finished or waiting or countdown>0:
			countdown = maxf(0,countdown-dt)
			for player in players.values():
				player.buttons = 0
			return
	var live := []
	for id in players:
		var p: Actor = players[id]
		input_age[id] += dt
		if id != 1 and input_age[id]>0.3:
			p.move = Vector2.ZERO
			p.buttons = 0
		if gun_game and p.dead:
			p.bleed_left -= dt
			if p.bleed_left<=0:
				arena_spawn(p)
				if bots.has(id):
					bots[id] = ArenaBot.new(bots[id].skill)
			continue
		if bots.has(id):
			bots[id].drive(self,p,dt)
		p.walk(dt)
		p.max_ammo_notice = maxf(0.0,p.max_ammo_notice-dt)
		if p.hp>0:
			live.append(p)
			handle_gun(p,dt)
		else:
			p.blade_time = 0.0
			p.sword_time = 0.0
			p.infinite_time = maxf(0.0,p.infinite_time-dt)
		p.buttons &= ~EDGES
	if gun_game:
		return
	advance_breaker(dt)
	advance_revives(dt,live)
	if live.is_empty():
		end_run()
		return
	if waiting:
		return
	advance_drops(dt)
	if countdown>0:
		countdown -= dt
		return
	breaches(dt,live)
	for z in infected.values():
		chase(z,live,dt)
	if not live.any(func(person): return person.hp>0):
		end_run()
	elif round_cleared():
		next_wave()

func handle_gun(p: Actor,dt: float):
	if not (p.buttons & FIRE) or p.reload_time>0 or p.sword_time>0:
		p.spin = 0
	p.recharge(dt)
	p.throw_delay = maxf(0,p.throw_delay-dt)
	p.infinite_time = maxf(0.0,p.infinite_time-dt)
	if p.sword_time>0:
		p.sword_time = maxf(0.0,p.sword_time-dt)
		if p.sword_time==0:
			p.blade_time = 0.0
	p.cooldown -= dt
	p.recover_health(dt)
	if gun_game:
		p.buttons &= ~(USE|REPAIR|SWITCH|Actor.THROW)
		p.reserves[0] = Actor.WEAPONS[p.weapon][6]
	if p.buttons & REPAIR and p.blade_time<=0 and ally_near(p):
		p.reload_time = 0
		p.patch_time = 0
		return
	var lever := station.breaker
	if lever.owner_id and players.get(lever.owner_id)==p:
		return
	if p.buttons & REPAIR and not lever.owner_id and p.blade_time<=0 and p.slide_left<=0 and station.facing_breaker(p) and not ally_near(p):
		lever.owner_id = players.find_key(p)
		p.reload_time = 0
		p.patch_time = 0
		return
	if (p.buttons&Actor.KNIFE or (p.sword_active and p.buttons&FIRE)) and p.blade_time<=0:
		p.blade_time = Actor.SWING
		p.reload_time = 0.0
		p.patch_time = 0
	if p.blade_time>0:
		var before := p.blade_time
		p.blade_time = maxf(0.0,before-dt)
		if before>Actor.IMPACT and p.blade_time<=Actor.IMPACT:
			knife_contact(p)
		return
	if not gun_game:
		patch(p,dt)
	if p.buttons & USE:
		if ally_near(p):
			return
		if station.at_locker(p.position):
			p.suited = true
		elif station.at_bench(p.position):
			p.modify_weapon()
		elif station.at_shields(p.position):
			if station.powered and p.shield<0 and p.points>=Station.SHIELD_PRICE:
				p.points -= Station.SHIELD_PRICE
				p.shield = Actor.SHIELD_CAPACITY
		else:
			var gate := gate_near(p)
			if gate>=0:
				var price := station.door_price()
				if p.points>=price:
					p.points -= price
					station.set_doors(station.opened | (1<<gate))
			else:
				var shop := station_near(p)
				if shop!=2 or station.powered:
					p.buy(shop)
	if p.sword_active:
		return
	if p.buttons & Actor.THROW and p.grenades>0 and p.throw_delay<=0 and not waiting and p.hp>0:
		p.grenades -= 1
		p.throw_delay = 0.55
		cyber.launch(p)
		return
	if p.buttons & SWITCH:
		p.swap_guns()
	var spec: Array = Actor.WEAPONS[p.weapon]
	var slot := p.slot
	if p.reload_time>0:
		p.reload_time = maxf(0,p.reload_time-dt)
		if p.reload_time==0:
			# Commit the transfer only on completion so interruptions cannot consume ammo.
			var loaded := mini(p.max_magazine()-p.magazines[slot],p.reserves[slot])
			p.magazines[slot] += loaded
			p.reserves[slot] -= loaded
	elif p.infinite_time<=0 and p.reserves[slot]>0 and p.magazines[slot]<p.max_magazine() and (p.buttons & RELOAD or p.magazines[slot]==0):
		p.reload_time = p.reload_duration()
	elif p.buttons & FIRE and p.cooldown<=0 and (p.infinite_time>0 or p.magazines[slot]>0):
		if p.infinite_time<=0:
			p.magazines[slot] -= 1
		p.cooldown = p.fire_interval()
		p.shots += 1
		shoot(p,spec)

func shoot(p: Actor,spec: Array):
	var start := p.position+Vector3.UP*p.eye
	var direction := p.basis * Basis(Vector3.RIGHT,p.pitch)
	var rays := PackedVector3Array()
	for i in spec[5]:
		var spread := 0.0 if not i else (0.062 if p.buttons&AIM else 0.115)
		rays.append(direction * Vector3(randf_range(-spread,spread),randf_range(-spread,spread),-1))
	var muzzle := direction*Vector3(0 if p.buttons&AIM else 0.16,-0.12,-0.52)
	var power: float = spec[1]*(1.3 if Actor.Mod.DAMAGE in p.mods[p.slot] else 1.0)
	var upgraded := not gun_game and p.is_evolved()
	if upgraded and p.weapon==3:
		p.spin = mini(10,p.spin+1)
	var charged := upgraded and p.charged_shot()
	launch_bolts(p,start,rays,muzzle,p.weapon,power,upgraded,charged)
	if online and multiplayer.get_peers().size():
		trace.rpc(players.find_key(p),start,rays,muzzle,p.weapon,upgraded,charged)

@rpc("authority","call_remote","unreliable",3)
func trace(id: int,start: Vector3,rays: PackedVector3Array,muzzle: Vector3,gun: int,upgraded: bool,charged: bool):
	if active and players.has(id):
		launch_bolts(players[id],start,rays,muzzle,gun,0,upgraded,charged)

func launch_bolts(p: Actor,start: Vector3,rays: PackedVector3Array,muzzle: Vector3,gun: int,power: float,upgraded := false,charged := false):
	for i in rays.size():
		var bolt := Plasma.new()
		bolt.evolved = upgraded
		bolt.charged = charged
		bolt.pvp = gun_game
		bolts.add_child(bolt)
		bolt.launch(p,start,rays[i],muzzle,gun,power,p.shots,i==0)

func cannon_impact(bolt: Plasma, result: Dictionary):
	var owner_actor: Actor = bolt.shooter
	if not is_instance_valid(owner_actor) or owner_actor.weapon!=Actor.CANNON or not players.values().has(owner_actor):
		return
	var center: Vector3 = result.position+result.normal*0.06
	# Resolve the blast together. One projectile can advance at most one stage.
	var stage_before := owner_actor.weapon
	for target: Actor in players.values():
		if target==owner_actor or target.dead:
			continue
		var aim := target.position+Vector3.UP*target.eye*0.7
		var distance := center.distance_to(aim)
		var direct: bool = result.collider==target
		if not direct:
			if distance>=Plasma.BLAST_RADIUS:
				continue
			var ray := PhysicsRayQueryParameters3D.create(center,aim,1)
			if not get_world_3d().direct_space_state.intersect_ray(ray).is_empty():
				continue
		var power := bolt.damage if direct else bolt.damage*(1.0-distance/Plasma.BLAST_RADIUS)
		arena_damage(owner_actor,target,maxi(1,roundi(power)),false,stage_before)

func advance_bolts(dt: float):
	for bolt: Plasma in bolts.get_children():
		if bolt.is_queued_for_deletion():
			continue
		var result := bolt.step(dt)
		if not multiplayer.is_server() or result.is_empty():
			continue
		if gun_game and bolt.weapon_id==Actor.CANNON:
			cannon_impact(bolt,result)
			continue
		if not result.collider is Actor:
			if bolt.evolved and is_instance_valid(bolt.shooter):
				evolutions.impact(self,bolt,null,result)
			continue
		var z: Actor = result.collider
		if not is_instance_valid(bolt.shooter) or z.hp<=0:
			continue
		var p: Actor = bolt.shooter
		var head: bool = result.position.y-z.position.y>1.54 and not (wave==1 and bolt.pistol)
		if gun_game:
			arena_hit(p,z,bolt,head)
			continue
		z.hp -= roundi(bolt.damage*(2.2 if head else 1.0))
		if not p.scored.has(bolt.number):
			p.award(10)
			p.hit += 1
			p.scored.append(bolt.number)
			if p.scored.size()>48:
				p.scored.pop_front()
		resolve_kill(p,z,bolt.direction)
		if bolt.evolved:
			evolutions.impact(self,bolt,z,result)

func round_cleared() -> bool:
	return remaining==0 and infected.is_empty() and incoming()==0

# Separate short-lived visual remains from the live roster immediately.
func retire_alien(z: Actor, id: int, direction := Vector3.ZERO):
	z.falling = true
	z.direct_fall(direction,id)
	# Repeat the latest impacts across snapshots so one lost packet is harmless.
	if online and multiplayer.is_server():
		death_vectors[id] = direction
		impact_snapshots = 10
		if death_vectors.size()>12:
			death_vectors.erase(death_vectors.keys()[0])
	lay_trace(z,id)
	z.collision_layer = 0
	z.collision_mask = 0
	fallen.append(z)
	if fallen.size()>12:
		fallen.pop_front().queue_free()

func lay_trace(z: Actor,id: int):
	var trace := Ichor.instantiate() as Node3D
	var surface := trace.find_child("*",true,false) as MeshInstance3D
	var film := ShaderMaterial.new()
	film.shader = Film
	film.set_shader_parameter("tint",FLUIDS[z.species])
	surface.material_override = film
	surface.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(trace)
	traces.append(trace)
	if traces.size()>20:
		traces.pop_front().queue_free()
	var push := z.basis*z.fall_push
	trace.position = z.position+push
	trace.position.y = 0.016+0.0003*(id%20)
	trace.rotation.y = atan2(push.x,push.z) if push.length_squared()>0 else z.rotation.y
	trace.scale = Vector3.ONE*(1.24 if z.species in [Actor.Species.ORACLE,Actor.Species.WARDEN] else 0.94)
	var tween: Tween = trace.create_tween().set_process_mode(Tween.TWEEN_PROCESS_PHYSICS)
	tween.tween_interval(z.FALL_LENGTH[z.species]*0.64)
	var spread := func(value: float): film.set_shader_parameter("bloom",value)
	tween.tween_method(spread,0.0,1.0,0.28)
	var cool := func(value: float): film.set_shader_parameter("heat",value)
	tween.tween_method(cool,1.0,0.0,1.5)
	tween.tween_interval(2.8)
	tween.tween_method(spread,1.0,0.0,1.2)
	tween.tween_callback(func():
		traces.erase(trace)
		trace.queue_free())

func resolve_kill(p: Actor,z: Actor,direction := Vector3.ZERO):
	if z.hp>0 or z.falling or z.is_queued_for_deletion():
		return
	p.award(100)
	p.kills += 1
	var victim: int = infected.find_key(z)
	infected.erase(victim)
	retire_alien(z,victim,z.position-p.position if direction.is_zero_approx() else direction)
	# Check after removing this victim. Pending vent breaches count as enemies.
	if wave>0 and wave%MAX_AMMO_INTERVAL==0 and round_cleared():
		spawn_drop(Pickup.MAX_AMMO,z.position)
		return
	var roll := loot_rng.randf()
	if roll<SWORD_CHANCE:
		spawn_drop(Pickup.SWORD,z.position)
	elif roll<SWORD_CHANCE+INFINITE_CHANCE:
		spawn_drop(Pickup.INFINITE,z.position)

func spawn_drop(kind: int,pos: Vector3):
	drop_serial += 1
	add_drop(drop_serial,kind,pos)

func add_drop(id: int,kind: int,pos: Vector3):
	var item := Pickup.new()
	item.position = pos
	item.build(kind)
	add_child(item)
	drops[id] = item

# Only the simulation host awards pickups. Guests mirror the host's remaining
# items, so packet loss and late joins don't duplicate a collection.
func advance_drops(dt: float):
	for id in drops.keys():
		var item: Pickup = drops[id]
		item.life -= dt
		if item.life>0:
			var nearest := 1.3*1.3
			var collector: Actor
			for p: Actor in players.values():
				var dist := item.position.distance_squared_to(p.position)
				if p.hp<=0 or dist>nearest or (item.kind==Pickup.SWORD and p.sword_time>0):
					continue
				var ray := PhysicsRayQueryParameters3D.create(p.position+Vector3.UP,item.position+Vector3.UP,1)
				if get_world_3d().direct_space_state.intersect_ray(ray).is_empty():
					collector = p
					nearest = dist
			if not collector:
				continue
			if item.kind==Pickup.MAX_AMMO:
				for p: Actor in players.values():
					p.refill_loadout()
			elif item.kind==Pickup.INFINITE:
				for p: Actor in players.values():
					p.infinite_time = AMMO_SECONDS
					p.reload_time = 0.0
			else:
				collector.sword_time = SWORD_SECONDS
				collector.blade_time = 0.0
				collector.reload_time = 0.0
		item.queue_free()
		drops.erase(id)

func knife_contact(p: Actor):
	var forward := -p.basis.z
	var best: Actor
	var distance := 3.15 if p.sword_active else 1.65
	var targets := players if gun_game else infected
	for z: Actor in targets.values():
		if z==p or z.dead:
			continue
		var delta := z.position-p.position
		var flat := delta.slide(Vector3.UP)
		if delta.length()>distance or absf(delta.y)>1.05:
			continue
		if flat.length()>0.2 and flat.normalized().dot(forward)<0.62:
			continue
		if clear_path(p,z):
			if p.sword_time>0:
				z.hp -= SWORD_DAMAGE
				p.hit += 1
				p.award(10)
				resolve_kill(p,z)
				continue
			best = z
			distance = delta.length()
	if best:
		if gun_game:
			var sword := p.weapon==Actor.SWORD
			arena_damage(p,best,Actor.WEAPONS[Actor.SWORD][1] if sword else 25,not sword)
			return
		best.hp -= 120
		p.hit += 1
		p.award(10)
		resolve_kill(p,best)

func gate_near(p: Actor) -> int:
	for i in Station.GATES.size():
		if station.can_unlock(i) and p.position.distance_to(Station.GATES[i])<2.4:
			return i
	return -1

func vent_near(p: Actor) -> int:
	for i in Station.VENTS.size():
		var root: Node3D = station.vent_roots[i]
		if station.accessible(Station.VENTS[i]) and p.position.distance_to(root.position)<2.1:
			return i
	return -1

func patch(p: Actor,dt: float):
	var vent := vent_near(p) if p.buttons&REPAIR and p.hp>0 else -1
	if vent<0 or pressure[vent]>0 or seals[vent]>=3 or ally_near(p) or p.buttons&FIRE:
		p.patch_time = 0
		p.patching = -1
		return
	if p.patching!=vent:
		p.patching = vent
		p.patch_time = 0
	p.patch_time += dt
	if p.patch_time>=0.58:
		seals[vent] += 1
		p.patch_time = 0
		if p.patches<6:
			p.patches += 1
			p.award(10)

func breaches(dt: float,live: Array):
	spawn_delay -= dt
	if remaining>0 and spawn_delay<=0 and infected.size()<10+players.size()*4:
		var candidates := []
		for i in Station.VENTS.size():
			if station.accessible(Station.VENTS[i]) and pressure[i]<=0 and rest[i]<=0:
				candidates.append(i)
		candidates.shuffle()
		var best := -1.0
		var chosen := -1
		for i in candidates:
			var nearest := 100.0
			for p in live:
				nearest = minf(nearest,Station.VENTS[i].distance_to(p.position))
			if nearest>best:
				best = nearest
				chosen = i
			if best>5:
				break
		if chosen>=0:
			pressure[chosen] = 0.9
			remaining -= 1
			spawn_delay = maxf(0.35,1.52-wave*0.05)/sqrt(players.size())
	for i in Station.VENTS.size():
		rest[i] -= dt
		if pressure[i]<=0:
			continue
		pressure[i] -= dt
		if pressure[i]>0:
			continue
		if seals[i]>0:
			seals[i] -= 1
			pressure[i] = 0.62
		else:
			pressure[i] = 0.0
			rest[i] = 1.6
			serial += 1
			var z := spawn_at(Station.VENTS[i],true)
			z.rotation.y = PI if z.position.z<0 else 0
			wave_spawned += 1
			z.hp = 120+9*(wave-1)
			if oracle_pending:
				oracle_pending = false
				z.specialize(Actor.Species.ORACLE)
				z.hp *= 12+6*(players.size()-1)
				z.boss_max_hp = z.hp
			elif needle_round():
				z.specialize(Actor.Species.NEEDLEBACK)
				z.hp = roundi(z.hp*0.75)
			elif elite_budget>0:
				z.specialize(Actor.Species.WARDEN if elite_budget%2==0 else Actor.Species.SIPHON)
				elite_budget -= 1
			elif mixed_slots.has(wave_spawned):
				z.specialize(mixed_slots[wave_spawned])
			if z.species==Actor.Species.WARDEN:
				z.hp = roundi(z.hp*2.2)
			elif z.species==Actor.Species.SIPHON:
				z.hp = roundi(z.hp*1.45)
			start_entry(z,i,0.0)
			infected[serial] = z

func start_entry(z: Actor, vent: int, age: float):
	z.entry_vent = vent
	z.entry_time = age
	z.entry_yaw = PI if Station.VENTS[vent].z<0 else 0.0
	z.entry_depth = absf(station.vent_roots[vent].position.z-Station.VENTS[vent].z)
	station.clearance[vent] = maxf(station.clearance[vent],0.92-age)

func incoming() -> int:
	var n := 0
	for time in pressure:
		if time>0:
			n += 1
	return n

const EARLY_WINDUP := [0.55,0.46,0.38]

func chase(z: Actor,live: Array,dt: float):
	if z.stunned>0:
		z.stunned = maxf(0,z.stunned-dt)
		z.velocity = Vector3.ZERO
		return
	# Re-evaluate between attacks, including allies downed earlier this tick.
	var prey: Actor
	var nearest := INF
	for p: Actor in live:
		if p.hp<=0 or p.dead:
			continue
		var distance := p.position.distance_squared_to(z.position)
		if distance<nearest or (distance==nearest and p.get_instance_id()==z.prey_id):
			nearest = distance
			prey = p
	if not prey:
		z.velocity = Vector3.ZERO
		return
	if z.eclipse and z.eclipse.tick(dt,prey,live):
		z.velocity = Vector3.ZERO
		z.cooldown = maxf(z.cooldown-dt,0)
		return
	if z.prey_id!=prey.get_instance_id():
		z.prey_id = prey.get_instance_id()
		z.path.clear()
		z.path_time = 0
	# During the tell, the facing direction is locked. A missed sting still
	# consumes recovery time. The existing replicated cooldown drives the rig.
	if z.species==Actor.Species.NEEDLEBACK and z.cooldown>Actor.STRIKE_INTERVAL:
		z.cooldown -= dt
		z.velocity = Vector3.ZERO
		if z.cooldown<=Actor.STRIKE_INTERVAL:
			for candidate: Actor in live:
				var offset := candidate.position-z.position
				if candidate.hp<=0 or offset.length()>1.65 or not clear_path(z,candidate):
					continue
				if -z.basis.z.dot(offset.normalized())>0.8:
					candidate.take_hit(34)
					if candidate.hp==0:
						candidate.down(BLEED_SECONDS if players.size()>1 else 0.0)
					break
		return
	# Reuse the replicated attack clock. A missed swing still costs recovery.
	var winding := z.species==Actor.Species.HUNTER and z.cooldown>Actor.STRIKE_INTERVAL
	z.cooldown -= dt
	z.path_time -= dt
	var delta := prey.position-z.position
	if delta.length()<1.35 and clear_path(z,prey):
		z.path_time = 0
		if delta.slide(Vector3.UP).length_squared()>0.001:
			z.rotation.y = atan2(-delta.x,-delta.z)
		if z.cooldown<=0 and z.species==Actor.Species.NEEDLEBACK:
			z.cooldown = Actor.STRIKE_INTERVAL+Actor.STING_WINDUP
		elif z.cooldown<=0 and z.species==Actor.Species.HUNTER and wave>=1 and wave<=EARLY_WINDUP.size():
			z.cooldown = Actor.STRIKE_INTERVAL+EARLY_WINDUP[wave-1]
		elif (z.cooldown<=0 or (winding and z.cooldown<=Actor.STRIKE_INTERVAL)) and prey.hp>0:
			prey.take_hit(34)
			if prey.hp==0:
				prey.down(BLEED_SECONDS if players.size()>1 else 0.0)
			if z.species==Actor.Species.SIPHON:
				prey.stamina = 0
				prey.recovery = 1.4
				prey.exhausted = true
			z.cooldown = Actor.STRIKE_INTERVAL
		z.velocity = Vector3.ZERO
		return
	if z.path_time<=0:
		z.path_time = randf_range(0.22,0.36)
		z.path = NavigationServer3D.map_get_path(get_world_3d().navigation_map,z.position,station.path_target(z.position,prey.position),true)
	while not z.path.is_empty() and (z.path[0]-z.position).slide(Vector3.UP).length()<0.32:
		z.path.remove_at(0)
	if not z.path.is_empty():
		delta = z.path[0]-z.position
	var dir := delta.slide(Vector3.UP).normalized()
	for other in infected.values():
		var diff: Vector3 = z.position-other.position
		if diff.length()<0.75 and other!=z:
			dir += diff.slide(Vector3.UP).normalized()*(0.75-diff.length())*1.4
	dir = dir.limit_length()
	if dir.length()>0.1:
		z.rotation.y = atan2(-dir.x,-dir.z)
	var speed := minf(4.55,1.37+wave*0.12)
	if z.species==Actor.Species.NEEDLEBACK:
		speed = minf(6.3,speed*1.88)
	elif z.species==Actor.Species.ORACLE:
		speed = minf(2.7,speed*0.6)
	elif z.species==Actor.Species.SIPHON:
		speed = minf(5.45,speed*1.45)
	elif z.species==Actor.Species.WARDEN:
		speed *= 0.85
	else:
		for other: Actor in infected.values():
			if other.species==Actor.Species.WARDEN and z.position.distance_squared_to(other.position)<25 and clear_path(z,other):
				speed *= 1.3
				break
	z.velocity = dir*speed+Vector3.DOWN*2
	z.move_and_slide()

func set_music_volume(value: float):
	feedback.set_music_volume(value)
