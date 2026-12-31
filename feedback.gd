extends Node3D

const BOLT = preload("res://audio/bolt.ogg")
const SLASH = preload("res://audio/blade.ogg")
const GROWL = preload("res://audio/growl.ogg")
const RELOAD = preload("res://audio/reload.ogg")
const SEAL = preload("res://audio/seal.ogg")
const PLAYER_HIT := preload("res://audio/player_hit.wav")
const ALIEN_WALK := preload("res://audio/alien_walk.ogg")
var alien_strides := {}
var skitter_delay := 0.0
const WALK := [
	preload("res://audio/walk_1.ogg"), preload("res://audio/walk_2.ogg"),
	preload("res://audio/walk_3.ogg"), preload("res://audio/walk_4.ogg")
]
const LOCAL_WALK_DB := -15.0
const REMOTE_WALK_DB := -3.0
const PITCHES = [1.08,1.22,0.62,1.47,0.87,0.72,0.97,0.77,0.57,0.43,1.36,1.0]
var previous := {}
var panels := []
var roar_time := 0.0
var lamps := []
var pulses := []
var clock := 0.0
var voices := Node3D.new()

func setup(station):
	add_child(voices)
	for i in station.GATES.size():
		var pos: Vector3 = station.GATES[i]
		var light := OmniLight3D.new()
		light.position = pos+Vector3.UP*2.8+Vector3.BACK.rotated(Vector3.UP,station.ANGLES[i])*1.55
		light.omni_range = 5.3
		add_child(light)
		lamps.append(light)

func reset():
	for node in voices.get_children():
		node.queue_free()
	previous.clear()
	alien_strides.clear()
	skitter_delay = 0.0
	panels.clear()
	roar_time = 0
	for item in pulses:
		item[0].queue_free()
	pulses.clear()

func play(clip: AudioStream,pos: Vector3,db: float,pitch: float,local:=false):
	if DisplayServer.get_name()=="headless" or voices.get_child_count()>=32:
		return
	var source
	if local:
		source = AudioStreamPlayer.new()
	else:
		source = AudioStreamPlayer3D.new()
		source.position = pos
		source.unit_size = 4.5
		source.max_distance = 25.0
		source.max_db = db
	voices.add_child(source)
	source.stream = clip
	source.volume_db = db
	source.pitch_scale = pitch if clip==PLAYER_HIT else pitch*randf_range(0.95,1.05)
	source.finished.connect(source.queue_free)
	source.play()

func flash(pos: Vector3,tint: Color):
	if pulses.size()>=5:
		return
	var light := OmniLight3D.new()
	add_child(light)
	light.position = pos
	light.omni_range = 3.1
	light.light_color = tint
	pulses.append([light,0.22])

func tick(game,mine,dt: float):
	clock += dt
	for i in lamps.size():
		var unlocked: bool = game.station.opened & (1<<i)
		var t: float = game.station.gates[i][2]
		lamps[i].light_color = Color("49e4fe") if unlocked else Color("ff923d")
		lamps[i].light_energy = (0.66+3.7*sin(PI*minf(t/1.2,1))) if unlocked else (0.54+0.21*sin(clock*2+i))
	for i in range(pulses.size()-1,-1,-1):
		var item: Array = pulses[i]
		item[1] -= dt
		item[0].light_energy = maxf(0,item[1]*18)
		if item[1]<=0:
			item[0].queue_free()
			pulses.remove_at(i)
	if panels.size():
		for i in panels.size():
			if panels[i]!=game.seals[i]:
				var damaged: bool = panels[i]>game.seals[i]
				var point: Vector3 = game.Station.VENTS[i]+Vector3.UP
				play(SEAL if damaged else RELOAD,point,-9 if damaged else -8,0.91 if damaged else 1.23)
				flash(point,Color.ORANGE_RED if damaged else Color.AQUAMARINE)
	panels = game.seals.duplicate()
	for id in previous.keys():
		if not game.players.has(id):
			previous.erase(id)
	for id in game.players:
		var p = game.players[id]
		var local: bool = p==mine
		var pos: Vector3 = p.position+Vector3.UP
		var old: Array = previous.get(id,[0,0.0,0.0,p.position,0.0,false,p.hp,p.hit,0])
		var step_index: int = old[8]
		var stride: float = old[4]
		var grounded: bool = p.is_on_floor() if local or game.multiplayer.is_server() else absf(p.position.y-old[3].y)<0.01
		if old[0]!=p.shots:
			play(BOLT,pos,-7.0 if local else -12.0,PITCHES[p.weapon],local)
		if p.blade_time>old[1]+0.1:
			play(SLASH,pos,-5,1.0,local)
			flash(pos-p.basis.z*0.74,Color("46ecff"))
		if p.reload_time>old[2]+0.1:
			play(RELOAD,pos,-7,0.91,local)
		if local and p.hit>old[7]:
			play(ALIEN_HIT,pos,-3,1.0,true)
		if p.hp<old[6]:
			play(PLAYER_HIT,pos,0.0 if local else -5.0,1.0,local)
		if grounded and p.hp>0:
			stride += Vector2(p.position.x-old[3].x,p.position.z-old[3].z).length()
			if stride>1.8 or (not old[5] and previous.has(id)):
				play(WALK[step_index],p.position,LOCAL_WALK_DB if local else REMOTE_WALK_DB,1.0 if old[5] else 0.74,local)
				step_index = (step_index+1)%WALK.size()
				stride = 0.0
		previous[id] = [p.shots,p.blade_time,p.reload_time,p.position,stride,grounded,p.hp,p.hit,step_index]
	alien_steps(game.infected,mine,dt)
	roar_time -= dt
	if roar_time<=0:
		var nearest := 18.0
		var monster
		for z in game.infected.values():
			var dist: float = z.position.distance_to(mine.position)
			if dist<nearest:
				nearest = dist
				monster = z
		if monster:
			play(GROWL,monster.position+Vector3.UP,-8,randf_range(0.8,1.13))
			roar_time = randf_range(1.65,3.1) if nearest<5 else 3.8

func alien_step_db(listener: Node3D, at: Vector3) -> float:
	var offset := (at-listener.position).slide(Vector3.UP)
	var behind := listener.basis.z.dot(offset.normalized())
	return -9.0+4.0*smoothstep(0.0,0.85,behind)

func alien_steps(horde: Dictionary, listener: Node3D, dt: float):
	skitter_delay = maxf(0,skitter_delay-dt)
	for id in alien_strides.keys():
		if not horde.has(id):
			alien_strides.erase(id)
	var closest := INF
	var source: Node3D
	for id in horde:
		var z: Node3D = horde[id]
		var last: Array = alien_strides.get(id,[z.position,0.0])
		var delta: Vector3 = z.position-last[0]
		var moved := Vector2(delta.x,delta.z).length()
		var stride: float = last[1]+moved
		var dist := listener.position.distance_squared_to(z.position)
		if moved>1.0 or dist>144.0:
			stride = 0.0
		elif stride>=1.05:
			# Prefer rear threats when several feet land at once.
			if alien_step_db(listener,z.position)>-8.0:
				dist *= 0.55
			stride -= 1.05
			if skitter_delay<=0 and dist<closest:
				closest = dist
				source = z
		alien_strides[id] = [z.position,stride]
	if source:
		play(ALIEN_WALK,source.position,alien_step_db(listener,source.position),1.0)
		skitter_delay = 0.31


const FADE_SECONDS := 1.25
var menu_music := AudioStreamPlayer.new()
var map_music := AudioStreamPlayer.new()
var music_level := 0.25
var map_mix := 0.0
var in_map := false
const ALIEN_HIT := preload("res://audio/alien_hit.ogg")

func _ready():
	add_child(menu_music)
	add_child(map_music)
	menu_music.stream = preload("res://audio/relay_pulse.ogg")
	map_music.stream = preload("res://audio/night_drive.ogg")
	set_process(false)

func set_music_volume(value: float):
	music_level = clampf(value,0.0,1.0)
	apply_mix()

func apply_mix():
	# Keep the original headroom and make the slider independent of the fade.
	menu_music.volume_linear = 0.5*music_level*(1.0-map_mix)
	map_music.volume_linear = 0.5*music_level*map_mix

func set_in_map(active: bool):
	in_map = active
	var next := map_music if active else menu_music
	apply_mix()
	if not next.playing:
		next.play()
	set_process(true)

func _process(dt: float):
	var target := 1.0 if in_map else 0.0
	map_mix = move_toward(map_mix,target,dt/FADE_SECONDS)
	apply_mix()
	if map_mix==target:
		var previous_track := menu_music if in_map else map_music
		previous_track.stop()
		set_process(false)

func last_vitals_changed(mine) -> bool:
	var old: Array = previous.get(multiplayer.get_unique_id(),[])
	return not old.is_empty() and old[6]!=mine.hp
