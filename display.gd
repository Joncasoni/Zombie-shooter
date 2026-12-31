extends CanvasLayer

const Actor = preload("res://actor.gd")
var game
var overlay := Control.new()
var column := VBoxContainer.new()
var status := Label.new()
var address := LineEdit.new()
var solo := Button.new()
var resume := Button.new()
var host := Button.new()
var join := Button.new()
var cancel := Button.new()
var settings := ConfigFile.new()
var sensitivity := HSlider.new()
var deadzone := HSlider.new()
var invert := CheckBox.new()
var bumpers := CheckBox.new()
var hud := Control.new()
var wave := Label.new()
var vitals := Label.new()
var ammo := Label.new()
var prompt := Label.new()
var reticle := Label.new()
var camera: Camera3D
var weapon: Node3D
var flash: OmniLight3D
var current := -1
var current_tier := -1
var driven := false
var last_shot := 0
var last_hit := 0
var kick := 0.0
var marker := 0.0
var aiming := false
var held := 0
var sound := AudioStreamPlayer.new()
var sounds := []

func text(label: Label,parent: Control, value: String,size: int):
	parent.add_child(label)
	label.text = value
	label.add_theme_font_size_override("font_size",size)
	label.add_theme_constant_override("outline_size",5)
	label.add_theme_color_override("font_outline_color",Color("151518"))
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE

func button(b: Button, title: String, action: Callable):
	column.add_child(b)
	b.text = title
	b.custom_minimum_size.y = 38
	b.pressed.connect(action)

func setting(name: String, slider: HSlider, low: float, high: float, initial: float):
	var row := HBoxContainer.new()
	column.add_child(row)
	var label := Label.new()
	text(label,row,name,16)
	label.custom_minimum_size.x = 190
	slider.min_value = low
	slider.max_value = high
	slider.step = 0.01
	slider.value = settings.get_value("pad",name,initial)
	row.add_child(slider)
	slider.custom_minimum_size = Vector2(148,26)
	var value := Label.new()
	text(value,row,"%.2f"%slider.value,15)
	slider.value_changed.connect(func(v):
		value.text = "%.2f"%v
		store(name,v))

func store(key: String,value):
	settings.set_value("pad",key,value)
	settings.save("user://controls.cfg")

func setup(session):
	game = session
	settings.load("user://controls.cfg")
	add_child(hud)
	hud.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	text(wave,hud,"",22)
	wave.position = Vector2(26,20)
	text(vitals,hud,"",21)
	vitals.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_LEFT)
	vitals.position += Vector2(28,-86)
	text(ammo,hud,"",21)
	ammo.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	ammo.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_RIGHT)
	ammo.position += Vector2(-420,-86)
	ammo.size.x = 395
	text(prompt,hud,"",21)
	prompt.set_anchors_and_offsets_preset(Control.PRESET_CENTER)
	prompt.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	prompt.position += Vector2(-445,80)
	prompt.size.x = 890
	text(reticle,hud,"+",26)
	reticle.set_anchors_and_offsets_preset(Control.PRESET_CENTER)
	reticle.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	reticle.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	reticle.position += Vector2(-24,-24)
	reticle.size = Vector2(48,48)
	add_child(overlay)
	overlay.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var bg := TextureRect.new()
	bg.texture = preload("res://art/relay.webp")
	bg.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	bg.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	overlay.add_child(bg)
	bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var scroll := ScrollContainer.new()
	overlay.add_child(scroll)
	scroll.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	scroll.offset_left = 48
	scroll.offset_top = 22
	scroll.offset_bottom = -12
	scroll.follow_focus = true
	scroll.add_child(column)
	column.custom_minimum_size.x = 414
	var brand := Label.new()
	text(brand,column,"DEAD SIGNAL",48)
	brand.modulate = Color("ff743a")
	text(Label.new(),column,"RELAY NINE    /    SURVIVAL    •    1 – 4",17)
	button(resume,"Resume",enter)
	button(solo,"Solo",func(): game.begin("solo"))
	button(host,"Host on this PC   /   UDP 24680",func(): game.begin("host"))
	column.add_child(address)
	address.placeholder_text = "Host IP address"
	address.text = settings.get_value("pad","address","127.0.0.1")
	button(join,"Join squad",func():
		store("address",address.text)
		game.begin("join",address.text))

	text(status,column,"",15)
	setting("Look speed",sensitivity,0.5,5,2.6)
	setting("Stick dead zone",deadzone,0.05,0.45,0.16)
	for check in [invert,bumpers]:
		column.add_child(check)
		check.text = "Invert vertical look" if check == invert else "Swap triggers and bumpers"
		check.button_pressed = settings.get_value("pad",check.text,false)
		check.toggled.connect(func(v): store(check.text,v))
	text(Label.new(),column,"WASD / LS   Move     Shift / L3   Sprint\nMouse / RS   Look     LMB / RT   Fire     RMB / LT   Aim\nR / X   Reload     E / A   Buy or revive     Q / Y   Swap\nEsc / Start   Options      •      Online play continues",15)
	button(cancel,"Leave",func(): game.leave())
	button(Button.new(),"Quit",func(): get_tree().quit())
	add_child(sound)
	for w in Actor.GUNS.size():
		var stream := AudioStreamWAV.new()
		stream.format = AudioStreamWAV.FORMAT_16_BITS
		stream.mix_rate = 22050
		var samples := PackedByteArray()
		samples.resize(11024)
		for i in 5512:
			var t := i/22050.0
			var amplitude := randf_range(-0.55,0.55)*exp(-t*29)+0.38*sin((780-20*w)*t/(1+7*t))*exp(-t*18)
			samples.encode_s16(i*2,int(amplitude*24000))
		stream.data = samples
		sounds.append(stream)
	menu("")

func menu(note: String):
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	overlay.show()
	hud.hide()
	for control in [solo,host,address,join]:
		control.visible = not game.active and not game.online
	resume.visible = game.active and not game.finished
	cancel.visible = game.online or game.active
	status.text = note
	if resume.visible:
		resume.grab_focus()
	elif cancel.visible:
		cancel.grab_focus()
	else:
		solo.grab_focus()

func enter():
	overlay.hide()
	hud.show()
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED

func attach(p: Actor):
	camera = Camera3D.new()
	camera.near = 0.025
	camera.position.y = 1.57
	p.add_child(camera)
	camera.current = true
	flash = OmniLight3D.new()
	flash.light_color = Color("ffab55")
	flash.omni_range = 4
	flash.position = Vector3(0.15,-0.15,-0.85)
	camera.add_child(flash)
	current = -1
	last_shot = 0
	last_hit = 0
	kick = 0
	held = 0

func equip(p: Actor):
	if is_instance_valid(weapon):
		weapon.queue_free()
	weapon = Node3D.new()
	weapon.position = Vector3(0.19,-0.21,-0.32)
	camera.add_child(weapon)
	current = p.weapon
	current_tier = p.tier
	var length: float = [0.34,0.61,0.78,0.45,0.81,0.68,0.74,0.62][current]
	var steel := Color("4b5153")
	var accent: Color = Actor.TINTS[p.tier] if current else Color("ff772c")
	p.part(weapon,Vector3(0,-0.085,0),Vector3(0.087,0.21,0.12),Actor.DARK).rotation.x = -0.17
	p.part(weapon,Vector3(0,0,-length/2),Vector3(0.105,0.105,length),steel)
	p.part(weapon,Vector3(0,0.056,-length/2),Vector3(0.087,0.013,length),Actor.DARK)
	p.part(weapon,Vector3(0,0.077,0),Vector3(0.105,0.034,0.026),Actor.DARK)
	p.part(weapon,Vector3(0,0.079,-length+0.025),Vector3(0.012,0.034,0.014),accent)
	p.part(weapon,Vector3(0,-0.015,-length),Vector3(0.083,0.076,0.18),Actor.DARK)
	if current in [2,5]:
		p.part(weapon,Vector3(0,-0.061,-length*0.7),Vector3(0.132,0.09,0.25),Color("884c2a"))
		p.part(weapon,Vector3(0,-0.069,-length),Vector3(0.065,0.06,0.165),Actor.DARK)
	if current in [4,6,7]:
		p.part(weapon,Vector3(0,0.073,-0.16),Vector3(0.124,0.024,0.16),Actor.DARK)
		for x in [-0.052,0.052]:
			p.part(weapon,Vector3(x,0.124,-0.16),Vector3(0.014,0.099,0.032),Actor.DARK)
		p.part(weapon,Vector3(0,0.17,-0.16),Vector3(0.12,0.015,0.032),Actor.DARK)
	if current==6:
		p.part(weapon,Vector3(-0.05,-0.135,-0.2),Vector3(0.21,0.18,0.15),Actor.UNIFORM)
	for side in [-1,1]:
		p.part(weapon,Vector3(side*0.036,0.088,0.014),Vector3(0.012,0.012,0.005),accent)
		p.part(weapon,Vector3(side*0.053,0.005,-length/2),Vector3(0.003,0.007,length*0.62),accent)
		for k in 6:
			p.part(weapon,Vector3(side*0.053,0.032,-0.026-k*0.018),Vector3(0.004,0.034,0.009),Actor.DARK)
	p.part(weapon,Vector3(0,-0.127,0.037),Vector3(0.16,0.185,0.18),Actor.DARK,true)
	p.part(weapon,Vector3(0.067,-0.2,0.18),Vector3(0.19,0.18,0.33),Actor.UNIFORM,true).rotation.y = 0.43
	if current:
		p.part(weapon,Vector3(0,-0.103,-0.175),Vector3(0.09,0.19,0.13),Actor.DARK)
		p.part(weapon,Vector3(-0.042,-0.08,-0.36),Vector3(0.18,0.15,0.23),Actor.DARK,true)
		for i in 9:
			p.part(weapon,Vector3(0,0,-0.22-i*0.022),Vector3(0.119,0.115,0.011),Actor.DARK)

func _input(event):
	if event is InputEventJoypadButton or event is InputEventJoypadMotion:
		driven = true
	elif event is InputEventMouseButton or event is InputEventKey:
		driven = false
	if event.is_action_pressed("ui_cancel") or (event is InputEventJoypadButton and event.button_index == JOY_BUTTON_START and event.pressed):
		if game.active and not overlay.visible:
			menu("Online match continues" if game.online else "Paused")
		elif game.active and not game.finished:
			enter()
		elif game.online:
			game.leave()
		get_viewport().set_input_as_handled()
	elif event is InputEventMouseMotion and game.active and not overlay.visible:
		var p: Actor = game.players.get(multiplayer.get_unique_id())
		if p and p.hp>0:
			look(p,event.relative*0.002)

func look(p: Actor,delta: Vector2):
	var scale := 0.56 if aiming else 1.0
	p.rotation.y -= delta.x*scale
	p.pitch = clampf(p.pitch-delta.y*scale,-1.4,1.4)

func stick(device: int,x: JoyAxis,y: JoyAxis) -> Vector2:
	var v := Vector2(Input.get_joy_axis(device,x),Input.get_joy_axis(device,y))
	return v.normalized()*clampf((v.length()-deadzone.value)/(1-deadzone.value),0,1)

func read(p: Actor,dt: float):
	p.move = Vector2.ZERO
	p.buttons = 0
	if overlay.visible or p.hp<=0:
		return
	var pads := Input.get_connected_joypads()
	var pad: int = pads.front() if pads.size() else -1
	var flags := 0
	var fire := Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT)
	aiming = Input.is_mouse_button_pressed(MOUSE_BUTTON_RIGHT)
	var sprint := Input.is_key_pressed(KEY_SHIFT)
	var interact := Input.is_key_pressed(KEY_E)
	var swap := Input.is_key_pressed(KEY_Q)
	var reload := Input.is_key_pressed(KEY_R)
	p.move = Vector2(int(Input.is_key_pressed(KEY_D))-int(Input.is_key_pressed(KEY_A)),int(Input.is_key_pressed(KEY_S))-int(Input.is_key_pressed(KEY_W)))
	if pad>=0:
		p.move += stick(pad,JOY_AXIS_LEFT_X,JOY_AXIS_LEFT_Y)
		var right := stick(pad,JOY_AXIS_RIGHT_X,JOY_AXIS_RIGHT_Y)
		if invert.button_pressed:
			right.y *= -1
		look(p,right*dt*sensitivity.value)
		fire = fire or (Input.is_joy_button_pressed(pad,JOY_BUTTON_RIGHT_SHOULDER) if bumpers.button_pressed else Input.get_joy_axis(pad,JOY_AXIS_TRIGGER_RIGHT)>0.36)
		aiming = aiming or (Input.is_joy_button_pressed(pad,JOY_BUTTON_LEFT_SHOULDER) if bumpers.button_pressed else Input.get_joy_axis(pad,JOY_AXIS_TRIGGER_LEFT)>0.36)
		sprint = sprint or Input.is_joy_button_pressed(pad,JOY_BUTTON_LEFT_STICK)
		interact = interact or Input.is_joy_button_pressed(pad,JOY_BUTTON_A)
		swap = swap or Input.is_joy_button_pressed(pad,JOY_BUTTON_Y)
		reload = reload or Input.is_joy_button_pressed(pad,JOY_BUTTON_X)
	p.move = p.move.limit_length()
	flags = int(fire)+2*int(sprint)+4*int(reload)+8*int(interact)+16*int(swap)+32*int(aiming)
	p.buttons = flags & ~(held & 28)
	held = flags

func update_display(p: Actor,dt: float):
	if game.finished:
		if not overlay.visible or resume.visible:
			menu("Squad lost   •   Round %d   •   %d kills"%[game.wave,p.kills])
		return
	if current!=p.weapon or current_tier!=p.tier:
		equip(p)
	if last_shot!=p.shots:
		last_shot = p.shots
		kick = 1
		sound.stream = sounds[current]
		sound.play()
	if last_hit!=p.hit:
		last_hit = p.hit
		marker = 0.15
	marker -= dt
	kick = maxf(0,kick-dt*8)
	flash.light_energy = 4.0 if kick>0.62 else 0.0
	var ads := aiming and p.reload_time<=0
	var dip := sin(PI*p.reload_time/float(Actor.GUNS[current][4])) if p.reload_time>0 else 0.0
	camera.fov = lerpf(camera.fov,54 if ads else 78,minf(dt*14,1))
	camera.rotation.x = p.pitch
	camera.position.y = 1.57 if p.hp else 0.55
	weapon.visible = p.hp>0
	var dest := Vector3(0,-0.128 if current in [4,6,7] else -0.104,-0.31) if ads else Vector3(0.19,-0.21,-0.32)
	dest.y += 0.005*sin(p.step)-dip*0.16
	dest.z += kick*0.055
	weapon.position = weapon.position.lerp(dest,minf(dt*20,1))
	weapon.rotation = Vector3(kick*0.084,0 if ads else 0.065,dip*0.83)
	reticle.text = "×" if marker>0 else "+"
	reticle.modulate = Color.ORANGE_RED if marker>0 or p.hurt>2.85 else Color.WHITE
	wave.text = "ROUND %02d    /    %d LEFT    •    %d/4"%[game.wave,game.remaining+game.infected.size(),game.players.size()]
	if game.waiting:
		wave.text = "SQUAD   %d/4    •    "%game.players.size()
		wave.text += "F / D-pad up to start" if multiplayer.is_server() else "Waiting for host"
	if game.countdown>0:
		wave.text += "    •    %ds"%ceili(game.countdown)
	vitals.text = "%d HP    /    %d KILLS\n%d PTS"%[p.hp,p.kills,p.points]
	vitals.modulate = Color.ORANGE_RED if p.hurt>2.8 else Color.WHITE
	ammo.text = "%s   %s\n%s"%[Actor.GUNS[current][0],Actor.TIERS[p.tier] if current else "", "RELOADING" if p.reload_time>0 else str(p.magazines[mini(current,1)])+"  /  ∞"]
	ammo.modulate = Actor.TINTS[p.tier] if current else Color.WHITE
	prompt.text = ""
	prompt.modulate = Color.WHITE
	var key := "[A]  " if driven else "[E]  "
	var shop: int = game.station_near(p)
	if p.hp<=0:
		prompt.text = "DOWN   /   Wait for a revive or the next round"
	elif game.ally_near(p):
		prompt.text = key+"Revive teammate"
	elif shop==2:
		prompt.text = "New stock next round" if p.sold else key+"%s %s   •   950 PTS"%[Actor.TIERS[p.quality],Actor.GUNS[p.offer][0]]
	elif shop>=0:
		prompt.text = key+["Vesper 31   •   650 PTS","Kiln 8   •   800 PTS"][shop]
	if shop>=0 and not game.ally_near(p) and p.hp>0 and not (shop==2 and p.sold):
		if p.points<[650,800,950][shop]:
			prompt.modulate = Color.SALMON
		elif shop==2:
			prompt.modulate = Actor.TINTS[p.quality]
