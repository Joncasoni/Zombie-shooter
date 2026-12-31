extends CanvasLayer

const Actor = preload("res://actor.gd")
var game
var options := VBoxContainer.new()
var join_panel := VBoxContainer.new()
var opt_button := Button.new()
var go_join := Button.new()
var exit_button := Button.new()
var back := Button.new()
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
var volume := HSlider.new()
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
const Armory = preload("res://armory.gd")
var weapon: Armory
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
const Knife = preload("res://cyberknife.gd")
var knife: Knife
var input_lock := false

func text(label: Label,parent: Control, value: String,size: int):
	parent.add_child(label)
	label.text = value
	label.add_theme_font_size_override("font_size",size)
	label.add_theme_constant_override("outline_size",5)
	label.add_theme_color_override("font_outline_color",Color("151518"))
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE

func button(b: Button, title: String, action: Callable, parent: Control=column):
	parent.add_child(b)
	b.alignment = HORIZONTAL_ALIGNMENT_LEFT
	b.add_theme_font_size_override("font_size",18)
	for state in ["normal","hover","focus","pressed"]:
		var style := StyleBoxFlat.new()
		style.bg_color = Color("0b202ac9") if state=="normal" else Color("164355eb")
		style.border_width_left = 3
		style.border_color = Color("426477") if state=="normal" else Color("ff9647")
		style.content_margin_left = 18
		b.add_theme_stylebox_override(state,style)
	b.add_theme_color_override("font_focus_color",Color("ffbc7e"))
	b.text = title
	b.custom_minimum_size.y = 45
	b.pressed.connect(action)

func setting(name: String, slider: HSlider, low: float, high: float, initial: float):
	var row := HBoxContainer.new()
	options.add_child(row)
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

func plate(label: Label, edge: Color):
	var panel := StyleBoxFlat.new()
	panel.bg_color = Color("07151dd9")
	panel.border_width_left = 3
	panel.border_color = edge
	panel.content_margin_left = 13
	panel.content_margin_right = 13
	panel.content_margin_top = 5
	panel.content_margin_bottom = 5
	label.add_theme_stylebox_override("normal",panel)
	label.add_theme_constant_override("outline_size",1)

func setup(session):
	game = session
	settings.load("user://controls.cfg")
	add_child(hud)
	hud.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	text(wave,hud,"",18)
	plate(wave,Color("ff8958"))
	wave.position = Vector2(26,20)
	text(vitals,hud,"",19)
	plate(vitals,Color("58d9ff"))
	vitals.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_LEFT)
	vitals.position += Vector2(28,-86)
	text(ammo,hud,"",19)
	plate(ammo,Color("58d9ff"))
	ammo.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	ammo.set_anchors_and_offsets_preset(Control.PRESET_TOP_RIGHT)
	ammo.position += Vector2(-289,20)
	ammo.size.x = 264
	text(prompt,hud,"",20)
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
	scroll.offset_left = 64
	scroll.offset_top = 36
	scroll.offset_bottom = -12
	scroll.follow_focus = true
	scroll.add_child(column)
	column.custom_minimum_size.x = 392
	column.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	column.add_theme_constant_override("separation",9)
	var call_sign := Label.new()
	text(call_sign,column,"//   RELAY  09    •    ORBITAL WATCH",15)
	call_sign.modulate = Color("77dce6")
	var brand := Label.new()
	text(brand,column,"DEAD SIGNAL",54)
	brand.modulate = Color("ecf3f4")
	var subtitle := Label.new()
	text(subtitle,column,"ROUND SURVIVAL     /     1–4 PLAYERS",15)
	subtitle.modulate = Color("ffab64")
	subtitle.custom_minimum_size.y = 46
	button(resume,"Resume",enter)
	button(solo,"Deploy solo",func(): game.begin("solo"))
	button(host,"Host squad",func(): game.begin("host"))
	button(go_join,"Join squad",func(): subpage(join_panel))
	column.add_child(join_panel)
	text(Label.new(),join_panel,"HOST ADDRESS     /     UDP 24680",15)
	join_panel.add_child(address)
	address.placeholder_text = "Host IP address"
	address.custom_minimum_size.y = 44
	address.text = settings.get_value("pad","address","127.0.0.1")
	button(join,"Connect",func():
		store("address",address.text)
		game.begin("join",address.text),join_panel)
	text(status,column,"",15)
	button(opt_button,"Controls & settings",func(): subpage(options))
	column.add_child(options)
	options.add_theme_constant_override("separation",9)
	setting("Sound level",volume,0,1,0.8)
	volume.value_changed.connect(set_volume)
	set_volume(volume.value)
	setting("Look speed",sensitivity,0.5,5,2.6)
	setting("Stick dead zone",deadzone,0.05,0.45,0.16)
	for check in [invert,bumpers]:
		options.add_child(check)
		check.text = "Invert vertical look" if check == invert else "Swap triggers and bumpers"
		check.button_pressed = settings.get_value("pad",check.text,false)
		check.toggled.connect(func(v): store(check.text,v))
	text(Label.new(),options,"WASD / LS   Move     Shift / L3   Sprint     C / LB   Crouch or slide\nMouse / RS   Look     LMB / RT   Fire     RMB / LT   Aim\nR / B   Reload     E / X   Buy, revive or patch     Q / Y   Swap\nSpace / A   Jump     V / R3   Cyber knife\nEsc / Start   Options      •      Online play continues",15)
	button(back,"Back",func(): menu(""))
	button(cancel,"Leave",func(): game.leave())
	button(exit_button,"Quit",func(): get_tree().quit())
	menu("")

func subpage(page: Control):
	for item in [solo,host,go_join,resume,opt_button,cancel,exit_button,status]:
		item.hide()
	back.show()
	page.show()
	if page==options:
		sensitivity.grab_focus()
	else:
		address.grab_focus()
		address.select_all()

func menu(note: String):
	options.hide()
	join_panel.hide()
	back.hide()
	exit_button.show()
	opt_button.visible = game.active or not game.online
	status.visible = not note.is_empty()
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	overlay.show()
	hud.hide()
	for control in [solo,host,go_join]:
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
	input_lock = true
	overlay.hide()
	hud.show()
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED

func attach(p: Actor):
	camera = Camera3D.new()
	camera.near = 0.025
	camera.position.y = 1.57
	p.add_child(camera)
	camera.current = true
	knife = Knife.new()
	camera.add_child(knife)
	knife.build()
	knife.hide()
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
	input_lock = true

func equip(p: Actor):
	if is_instance_valid(weapon):
		weapon.queue_free()
	weapon = Armory.new()
	weapon.position = Vector3(0.21,-0.215,-0.385)
	camera.add_child(weapon)
	current = p.weapon
	current_tier = p.tier
	weapon.build(current,current_tier if current else 0)
	flash.light_color = Armory.Plasma.COLORS[current]

func _input(event):
	if event is InputEventJoypadButton or event is InputEventJoypadMotion:
		driven = true
	elif event is InputEventMouseButton or event is InputEventKey:
		driven = false
	if event.is_action_pressed("ui_cancel") or (event is InputEventJoypadButton and event.button_index == JOY_BUTTON_START and event.pressed):
		if overlay.visible and back.visible:
			menu("")
		elif game.active and not overlay.visible:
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
	var low := Input.is_key_pressed(KEY_C) or Input.is_key_pressed(KEY_CTRL)
	var sprint := Input.is_key_pressed(KEY_SHIFT)
	var interact := Input.is_key_pressed(KEY_E)
	var swap := Input.is_key_pressed(KEY_Q)
	var reload := Input.is_key_pressed(KEY_R)
	var jump := Input.is_key_pressed(KEY_SPACE)
	var slash := Input.is_key_pressed(KEY_V) or Input.is_mouse_button_pressed(MOUSE_BUTTON_MIDDLE)
	p.move = Vector2(int(Input.is_key_pressed(KEY_D))-int(Input.is_key_pressed(KEY_A)),int(Input.is_key_pressed(KEY_S))-int(Input.is_key_pressed(KEY_W)))
	if pad>=0:
		p.move += stick(pad,JOY_AXIS_LEFT_X,JOY_AXIS_LEFT_Y)
		var right := stick(pad,JOY_AXIS_RIGHT_X,JOY_AXIS_RIGHT_Y)
		if invert.button_pressed:
			right.y *= -1
		look(p,right*dt*sensitivity.value)
		fire = fire or (Input.is_joy_button_pressed(pad,JOY_BUTTON_RIGHT_SHOULDER) if bumpers.button_pressed else Input.get_joy_axis(pad,JOY_AXIS_TRIGGER_RIGHT)>0.36)
		aiming = aiming or (Input.is_joy_button_pressed(pad,JOY_BUTTON_LEFT_SHOULDER) if bumpers.button_pressed else Input.get_joy_axis(pad,JOY_AXIS_TRIGGER_LEFT)>0.36)
		low = low or (Input.get_joy_axis(pad,JOY_AXIS_TRIGGER_LEFT)>0.4 if bumpers.button_pressed else Input.is_joy_button_pressed(pad,JOY_BUTTON_LEFT_SHOULDER))
		sprint = sprint or Input.is_joy_button_pressed(pad,JOY_BUTTON_LEFT_STICK)
		jump = jump or Input.is_joy_button_pressed(pad,JOY_BUTTON_A)
		slash = slash or Input.is_joy_button_pressed(pad,JOY_BUTTON_RIGHT_STICK)
		interact = interact or Input.is_joy_button_pressed(pad,JOY_BUTTON_X)
		swap = swap or Input.is_joy_button_pressed(pad,JOY_BUTTON_Y)
		reload = reload or Input.is_joy_button_pressed(pad,JOY_BUTTON_B)
	p.move = p.move.limit_length()
	flags = int(fire)+2*int(sprint)+4*int(reload)+8*int(interact)+16*int(swap)+32*int(aiming)+64*int(interact)
	flags |= Actor.CROUCH*int(low)+Actor.JUMP*int(jump)+Actor.KNIFE*int(slash)
	if input_lock:
		held = flags & (Actor.JUMP|Actor.KNIFE)
		input_lock = false
	p.buttons = flags & ~(held & game.EDGES)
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

	if last_hit!=p.hit:
		last_hit = p.hit
		marker = 0.15
	marker -= dt
	kick = maxf(0,kick-dt*8)
	flash.light_energy = 4.0 if kick>0.62 else 0.0
	knife.visible = p.blade_time>0 and p.hp>0
	if knife.visible:
		knife.pose(1.0-p.blade_time/Actor.SWING)
	var ads := aiming and p.reload_time<=0 and not knife.visible
	var dip := sin(PI*p.reload_time/float(Actor.GUNS[current][4])) if p.reload_time>0 else 0.0
	camera.fov = lerpf(camera.fov,54 if ads else 78,minf(dt*14,1))
	camera.rotation.x = p.pitch
	camera.position.y = p.eye if p.hp else 0.55
	weapon.visible = p.hp>0 and p.blade_time<0.5
	weapon.show_charge(float(p.magazines[mini(current,1)])/Actor.GUNS[current][2],kick)
	var dest := Vector3(0,-0.128 if current in [4,6,7] else -0.104,-0.31) if ads else Vector3(0.21,-0.215,-0.385)
	dest.y -= 0.48*smoothstep(0.0,0.12,p.blade_time)
	dest.y += 0.005*sin(p.step)-dip*0.16
	var recoil: float = kick*Actor.KICK[current]*(0.72 if ads else 1.0)
	dest.z += recoil*0.055
	weapon.position = weapon.position.lerp(dest,minf(dt*20,1))
	weapon.rotation = Vector3(recoil*0.084,0 if ads else 0.065,dip*0.83-p.slide_left*0.38)
	reticle.text = "×" if marker>0 else "+"
	reticle.modulate = Color.ORANGE_RED if marker>0 or p.hurt>2.85 else Color.WHITE
	wave.text = "ROUND %02d    /    %d LEFT    •    %d/4"%[game.wave,game.remaining+game.incoming()+game.infected.size(),game.players.size()]
	wave.text += "    /    "+game.Station.ZONES[game.Station.sector(p.position)]
	if game.waiting:
		wave.text = "SQUAD   %d/4    •    "%game.players.size()
		wave.text += "F / D-pad up to start" if multiplayer.is_server() else "Waiting for host"
	if game.countdown>0:
		wave.text += "    •    %ds"%ceili(game.countdown)
	if game.wave>0 and game.wave%5==0:
		wave.text += "    /    SURGE"
	vitals.text = "%d HP    /    %d KILLS\n%d PTS"%[p.hp,p.kills,p.points]
	var stance := "SLIDE" if p.slide_left>0 else ("LOW" if p.crouched else "SPRINT")
	vitals.text += "    /    %s %d%%"%[stance,roundi(p.stamina*25)]
	vitals.modulate = Color.ORANGE_RED if p.hurt>2.8 else Color.WHITE
	ammo.text = "%s   %s\n%s"%[Actor.GUNS[current][0],Actor.TIERS[p.tier] if current else "", "RELOADING" if p.reload_time>0 else str(p.magazines[mini(current,1)])+"  /  ∞"]
	ammo.modulate = Actor.TINTS[p.tier] if current else Color.WHITE
	prompt.text = ""
	prompt.modulate = Color.WHITE
	var key := "[X]  " if driven else "[E]  "
	var shop: int = game.station_near(p)
	var gate: int = game.gate_near(p)
	var vent: int = game.vent_near(p)
	if p.hp<=0:
		prompt.text = "DOWN   /   Wait for a revive or the next round"
	elif game.ally_near(p):
		prompt.text = key+"Revive teammate"
	elif game.station.at_breaker(p.position):
		prompt.text = key+"Power up Long Range and Night Shift"
	elif shop==2 and not game.station.powered:
		prompt.text = "OFFLINE   /   Restore the grid in Power Hall"
	elif gate>=0:
		prompt.text = key+"Unlock "+game.Station.ZONES[gate+1]+"   /   750 PTS"
		prompt.modulate = Color.SALMON if p.points<750 else Color.AQUAMARINE
	elif vent>=0:
		if game.pressure[vent]>0:
			prompt.text = "BREACH   /   Stand clear"
			prompt.modulate = Color.ORANGE_RED
		elif game.seals[vent]<3:
			prompt.text = "Hold "+key+"Patch vent   %d/3   %d%%"%[game.seals[vent],int(p.patch_time*100/0.58)]
			if p.patches<6:
				prompt.text += "   +10"
		else:
			prompt.text = "SEALED   /   3 of 3"
	elif shop==2:
		prompt.text = "New stock next round" if p.sold else key+"%s %s   •   950 PTS"%[Actor.TIERS[p.quality],Actor.GUNS[p.offer][0]]
	elif shop>=0:
		prompt.text = key+"%s   •   %d PTS"%[Actor.GUNS[shop+1][0],[650,800][shop]]
	if shop>=0 and (shop!=2 or game.station.powered) and not game.ally_near(p) and p.hp>0 and not (shop==2 and p.sold):
		if p.points<[650,800,950][shop]:
			prompt.modulate = Color.SALMON
		elif shop==2:
			prompt.modulate = Actor.TINTS[p.quality]

func set_volume(value: float):
	AudioServer.set_bus_mute(0,value<=0)
	AudioServer.set_bus_volume_db(0,linear_to_db(maxf(value,0.001)))
