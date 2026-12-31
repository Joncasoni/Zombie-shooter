extends Node3D

const Actor = preload("res://actor.gd")
const Station = preload("res://station.gd")
const Display = preload("res://display.gd")
const PORT := 24680
const FIRE := 1
const SPRINT := 2
const RELOAD := 4
const USE := 8
const SWITCH := 16
const AIM := 32
var players := {}
var infected := {}
var active := false
var online := false
var wave := 0
var remaining := 0
var countdown := 0.0
var spawn_delay := 0.0
var serial := 0
var finished := false
var view: Display
var sequence := 0
var history := []
var waiting := false
var send_timer := 0.0
var input_age := {}

func _ready():
	view = Display.new()
	add_child(view)
	view.setup(self)
	multiplayer.peer_disconnected.connect(remove_player)
	multiplayer.connection_failed.connect(leave.bind("Connection failed. Check the address and UDP port."))
	multiplayer.server_disconnected.connect(leave.bind("Host disconnected."))
	multiplayer.connected_to_server.connect(func(): ready_to_play.rpc_id(1))
	var args := OS.get_cmdline_user_args()
	if "--host" in args:
		begin("host")
	elif "--join" in args and args.find("--join")+1 < args.size():
		begin("join",args[args.find("--join")+1])
	elif "--solo" in args:
		begin("solo")

func begin(mode: String, address := ""):
	if active or online:
		return
	online = mode != "solo"
	if online:
		multiplayer.server_relay = false
		var peer := ENetMultiplayerPeer.new()
		var error := peer.create_server(PORT,3) if mode=="host" else peer.create_client(address.strip_edges(),PORT)
		if error != OK:
			online = false
			view.status.text = error_string(error)
			return
		multiplayer.multiplayer_peer = peer
		if mode == "join":
			view.menu("Connecting…")
			return
	add_player(1)
	active = true
	view.enter()
	waiting = online
	if not waiting:
		next_wave()

func leave(reason := ""):
	active = false
	online = false
	var old_peer := multiplayer.multiplayer_peer
	multiplayer.multiplayer_peer = OfflineMultiplayerPeer.new()
	if old_peer:
		old_peer.close()
	for group in [players,infected]:
		for actor in group.values():
			actor.queue_free()
		group.clear()
	history.clear()
	waiting = false
	input_age.clear()
	sequence = 0
	wave = 0
	finished = false
	view.menu(reason)

@rpc("any_peer","call_remote","reliable")
func ready_to_play():
	if multiplayer.is_server() and active and players.size()<4:
		var id := multiplayer.get_remote_sender_id()
		if not players.has(id):
			add_player(id)

func spawn_at(pos: Vector3, enemy: bool) -> Actor:
	var actor := Actor.new()
	actor.setup(enemy)
	add_child(actor)
	actor.position = pos
	actor.target = pos
	return actor

func add_player(id: int):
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
	players[id] = p
	p.roll()
	input_age[id] = 0.0
	if id == multiplayer.get_unique_id():
		p.model.hide()
		view.attach(p)
	print("Squad size: ",players.size())

func remove_player(id: int):
	if players.has(id):
		players[id].queue_free()
		players.erase(id)
		input_age.erase(id)

func next_wave():
	wave += 1
	countdown = 7 if wave>1 else 5
	remaining = 4+2*players.size()+(wave-1)*(2+players.size())
	spawn_delay = 0
	for p in players.values():
		if wave>1:
			p.points += 150
		p.hp = 100
		p.roll()
	print("Wave ",wave," / ",remaining)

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
	p.buttons = (flags & 63) | (p.buttons & (USE|SWITCH|RELOAD))
	input_age[id] = 0.0

func broadcast_state():
	if multiplayer.get_peers().is_empty():
		return
	var squad := {}
	var horde := {}
	for id in players:
		var p: Actor = players[id]
		squad[id] = p.pack()+[p.last_action]
	for id in infected:
		var z: Actor = infected[id]
		horde[id] = [z.position,z.rotation.y]
	snapshot.rpc(squad,horde,wave,remaining,countdown,finished,waiting)

@rpc("authority","call_remote","unreliable_ordered",2)
func snapshot(squad: Dictionary, horde: Dictionary, round_id: int, left: int, wait: float, over: bool, lobby: bool):
	var local := multiplayer.get_unique_id()
	if not squad.has(local):
		return
	if not active:
		active = true
		view.enter()
	wave = round_id
	remaining = left
	countdown = wait
	finished = over
	waiting = lobby
	for id in players.keys():
		if not squad.has(id):
			remove_player(id)
	for id in squad:
		var data: Array = squad[id]
		if not players.has(id):
			add_player(id)
			players[id].position = data[0]
		var p: Actor = players[id]
		p.unpack(data)
		if id == local:
			while history.size() and history[0][0] <= data[16]:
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
	for id in infected.keys():
		if not horde.has(id):
			infected[id].queue_free()
			infected.erase(id)
	for id in horde:
		var data: Array = horde[id]
		if not infected.has(id):
			infected[id] = spawn_at(data[0],true)
		infected[id].target = data[0]
		infected[id].rotation.y = data[1]

func _physics_process(dt: float):
	if not active:
		return
	if view.overlay.visible and not online:
		return
	var mine: Actor = players.get(multiplayer.get_unique_id())
	if not mine:
		return
	if not finished:
		if waiting and multiplayer.is_server() and not view.overlay.visible:
			var launch := Input.is_key_pressed(KEY_F)
			for device in Input.get_connected_joypads():
				launch = launch or Input.is_joy_button_pressed(device,JOY_BUTTON_DPAD_UP)
			if launch:
				waiting = false
				next_wave()
		view.read(mine,dt)
		if not multiplayer.is_server():
			sequence += 1
			command.rpc_id(1,sequence,mine.move,mine.rotation.y,mine.pitch,mine.buttons)
			var before := mine.position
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
	for group in [players,infected]:
		for a: Actor in group.values():
			var speed := a.velocity.length()
			if not multiplayer.is_server() and a != mine:
				speed = a.position.distance_to(a.target)*15
				a.position = a.position.lerp(a.target,minf(dt*15,1))
			a.animate(dt,speed)
	view.update_display(mine,dt)

func station_near(p: Actor) -> int:
	for i in 3:
		if p.position.distance_to(Station.STATIONS[i]) < 2.15:
			return i
	return -1

func ally_near(p: Actor) -> Actor:
	for b: Actor in players.values():
		if b.hp<=0 and b!=p and b.position.distance_to(p.position)<2.2 and clear_path(p,b):
			return b
	return null

func clear_path(a: Actor,b: Actor) -> bool:
	var q := PhysicsRayQueryParameters3D.create(a.position+Vector3.UP,b.position+Vector3.UP,1)
	return get_world_3d().direct_space_state.intersect_ray(q).is_empty()

func simulate(dt: float):
	var live := []
	for id in players:
		var p: Actor = players[id]
		input_age[id] += dt
		if id != 1 and input_age[id]>0.3:
			p.move = Vector2.ZERO
			p.buttons = 0
		p.walk(dt)
		if p.hp>0:
			live.append(p)
			handle_gun(p,dt)
		p.buttons &= ~(USE|SWITCH|RELOAD)
	if live.is_empty():
		finished = true
		return
	if waiting:
		return
	if countdown>0:
		countdown -= dt
		return
	spawn_delay -= dt
	if remaining>0 and spawn_delay<=0 and infected.size()<10+players.size()*4:
		var sites := Station.VENTS.duplicate()
		sites.shuffle()
		var pos: Vector3 = sites[0]
		var best := -1.0
		for point in sites:
			var nearest := 100.0
			for p in live:
				nearest = minf(nearest,point.distance_to(p.position))
			if nearest>best:
				best = nearest
				pos = point
			if best>5:
				break
		serial += 1
		var z := spawn_at(pos,true)
		z.hp = 75+20*(wave-1)
		infected[serial] = z
		remaining -= 1
		spawn_delay = maxf(0.35,1.55-wave*0.08)/sqrt(players.size())
	for z in infected.values():
		chase(z,live,dt)
	if remaining==0 and infected.is_empty():
		next_wave()

func handle_gun(p: Actor,dt: float):
	p.cooldown -= dt
	p.hurt -= dt
	if p.hurt < 0:
		p.hp = mini(100,p.hp+1)
		p.hurt = 0.045
	if p.buttons & USE:
		var ally := ally_near(p)
		if ally:
			ally.hp = 75
			ally.hurt = 0.8
		else:
			p.buy(station_near(p))
	if p.buttons & SWITCH and p.secondary:
		p.weapon = p.secondary if not p.weapon else 0
		p.cooldown = 0.24
		p.reload_time = 0
	var spec: Array = Actor.GUNS[p.weapon]
	var slot := mini(1,p.weapon)
	if p.reload_time>0:
		p.reload_time -= dt
		if p.reload_time<=0:
			p.magazines[slot] = spec[2]
	elif (p.buttons & RELOAD or p.magazines[slot]==0) and p.magazines[slot]<spec[2]:
		p.reload_time = spec[4]
	elif p.buttons & FIRE and p.cooldown<=0:
		p.magazines[slot] -= 1
		p.cooldown = spec[3]
		p.shots += 1
		shoot(p,spec)

func shoot(p: Actor,spec: Array):
	var start := p.position+Vector3.UP*1.57
	var direction := p.basis * Basis(Vector3.RIGHT,p.pitch)
	var scored := false
	for i in spec[5]:
		var spread := 0.0 if not i else (0.062 if p.buttons&AIM else 0.115)
		var ray := direction * Vector3(randf_range(-spread,spread),randf_range(-spread,spread),-1)
		var query := PhysicsRayQueryParameters3D.create(start,start+ray*45,5)
		var result := get_world_3d().direct_space_state.intersect_ray(query)
		if result.is_empty() or not result.collider is Actor:
			continue
		var z: Actor = result.collider
		if z.hp<=0:
			continue
		var head: bool = result.position.y-z.position.y>1.54
		var multiplier := 1.0+p.tier*0.2 if p.weapon else 1.0
		z.hp -= roundi(spec[1]*multiplier*(2.2 if head else 1.0))
		if not scored:
			p.points += 10
			p.hit += 1
			scored = true
		if z.hp<=0:
			p.points += 100
			p.kills += 1
			infected.erase(infected.find_key(z))
			z.collision_layer = 0
			z.queue_free()

func chase(z: Actor,live: Array,dt: float):
	var prey: Actor = live[0]
	for p in live:
		if p.position.distance_squared_to(z.position)<prey.position.distance_squared_to(z.position):
			prey = p
	z.cooldown -= dt
	z.path_time -= dt
	var delta := prey.position-z.position
	if delta.length()<1.35 and clear_path(z,prey):
		if z.cooldown<=0 and prey.hp>0:
			prey.hp = maxi(0,prey.hp-30)
			prey.hurt = 3.4
			z.cooldown = 1.12
		z.velocity = Vector3.ZERO
		return
	if z.path_time<=0:
		z.path_time = randf_range(0.22,0.36)
		z.path = NavigationServer3D.map_get_path(get_world_3d().navigation_map,z.position,prey.position,true)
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
	z.velocity = dir*minf(4.7,1.28+wave*0.21)+Vector3.DOWN*2
	z.move_and_slide()
