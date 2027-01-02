extends CanvasLayer

const Actor = preload("res://actor.gd")
const EvolutionVisual = preload("res://evolution_visual.gd")
const Controls = preload("res://controls.gd")
var controls := Controls.new()
var heading := VBoxContainer.new()
var bindings := VBoxContainer.new()
var remap := Button.new()
var binding_note := Label.new()
var binding_buttons := [{},{}]
var listening := ""
var listening_pad := false
var game
var options := VBoxContainer.new()
var join_panel := VBoxContainer.new()
var opt_button := Button.new()
var go_join := Button.new()
var friends_button := Button.new()
var friends_panel := preload("res://friends_panel.gd").new()
var exit_button := Button.new()
var back := Button.new()
var overlay := Control.new()
var results := preload("res://results.gd").new()
var column := VBoxContainer.new()
var status := Label.new()
var address := LineEdit.new()
var arena_button := Button.new()
var arena_panel := VBoxContainer.new()
var easy := Button.new()
var solo := Button.new()
var resume := Button.new()
var host := Button.new()
var join := Button.new()
var cancel := Button.new()
var settings := ConfigFile.new()
var settings_path := "user://controls.cfg"
var music := HSlider.new()
var volume := HSlider.new()
var sensitivity := HSlider.new()
var deadzone := HSlider.new()
var invert := CheckBox.new()
var bumpers := CheckBox.new()
var hud := Control.new()
var wave := Label.new()
var boss_status := Label.new()
var vitals := Label.new()
var field := Label.new()
var ammo := Label.new()
var reserve := Label.new()
var equipment := Label.new()
var bonus := Label.new()
var mod_counts := [0,0]
var mod_notice := ""
var mod_notice_time := 0.0
var prompt := Label.new()
var reticle := Label.new()
var camera: Camera3D
const Armory = preload("res://armory.gd")
var weapon: Armory
const Hands = preload("res://hands.gd")
var hands: Hands
const Discharge = preload("res://discharge.gd")
var plume: MeshInstance3D
var flash: OmniLight3D
var current := -1
var current_tier := -1
var evolution_glow: StandardMaterial3D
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
	settings.save(settings_path)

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
	settings.load(settings_path)
	add_child(hud)
	hud.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	text(wave,hud,"",18)
	plate(wave,Color("ff8958"))
	wave.position = Vector2(26,20)
	text(boss_status,hud,"",17)
	plate(boss_status,Color("ff45aa"))
	boss_status.set_anchors_and_offsets_preset(Control.PRESET_CENTER_TOP)
	boss_status.grow_horizontal = Control.GROW_DIRECTION_BOTH
	boss_status.position.y = 66
	boss_status.hide()
	text(vitals,hud,"",19)
	plate(vitals,Color("58d9ff"))
	vitals.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_LEFT)
	vitals.position += Vector2(28,-86)
	text(field,hud,"",16)
	plate(field,Color("44ebff"))
	field.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_LEFT)
	field.position += Vector2(28,-132)
	field.hide()
	text(ammo,hud,"",19)
	plate(ammo,Color("58d9ff"))
	ammo.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	ammo.set_anchors_and_offsets_preset(Control.PRESET_TOP_RIGHT)
	ammo.position += Vector2(-289,20)
	ammo.size.x = 264
	ammo.grow_horizontal = Control.GROW_DIRECTION_BEGIN
	text(reserve,hud,"",16)
	plate(reserve,Color("758c99"))
	reserve.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	reserve.set_anchors_and_offsets_preset(Control.PRESET_TOP_RIGHT)
	reserve.position += Vector2(-289,90)
	reserve.size.x = 264
	reserve.grow_horizontal = Control.GROW_DIRECTION_BEGIN
	text(equipment,hud,"",15)
	plate(equipment,Color("53deff"))
	equipment.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	equipment.set_anchors_and_offsets_preset(Control.PRESET_TOP_RIGHT)
	equipment.position.x -= 289
	equipment.size.x = 264
	equipment.hide()
	text(bonus,hud,"",17)
	plate(bonus,Color("60ffcf"))
	bonus.position = Vector2(26,66)
	bonus.hide()
	text(prompt,hud,"",20)
	prompt.set_anchors_and_offsets_preset(Control.PRESET_CENTER)
	prompt.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	plate(prompt,Color("80d6e0"))
	prompt.position += Vector2(-255,80)
	prompt.size.x = 510
	prompt.grow_horizontal = Control.GROW_DIRECTION_BOTH
	text(reticle,hud,"+",26)
	reticle.set_anchors_and_offsets_preset(Control.PRESET_CENTER)
	reticle.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	reticle.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	reticle.offset_left = -24
	reticle.offset_top = -24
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
	add_child(results)
	results.hide()
	results.closed.connect(func(): game.leave())
	column.custom_minimum_size.x = 392
	column.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	column.add_theme_constant_override("separation",9)
	column.add_child(heading)
	heading.add_theme_constant_override("separation",9)
	var call_sign := Label.new()
	text(call_sign,heading,"//   RELAY  09    •    ORBITAL WATCH",15)
	call_sign.modulate = Color("77dce6")
	var brand := Label.new()
	text(brand,heading,"DEAD SIGNAL",54)
	brand.modulate = Color("ecf3f4")
	var subtitle := Label.new()
	text(subtitle,heading,"RELAY NINE     /     1–4 PLAYERS",15)
	subtitle.modulate = Color("ffab64")
	subtitle.custom_minimum_size.y = 46
	button(resume,"Resume",enter)
	button(solo,"Deploy solo   /   Survival",func(): game.begin("solo"))
	button(host,"Host squad   /   Survival",func(): game.begin("host"))
	button(arena_button,"Gun Game   /   Bots or LAN",func(): subpage(arena_panel))
	column.add_child(arena_panel)
	arena_panel.add_theme_constant_override("separation",9)
	text(Label.new(),arena_panel,"GUN GAME    /    KNIFE KILLS DEMOTE",16)
	text(Label.new(),arena_panel,"Solo against three bots",15)
	button(easy,"Easy",func(): game.begin("solo","",true,0),arena_panel)
	button(Button.new(),"Medium",func(): game.begin("solo","",true,1),arena_panel)
	button(Button.new(),"Hard",func(): game.begin("solo","",true,2),arena_panel)
	button(Button.new(),"Host LAN   /   2–4 players",func(): game.begin("host","",true),arena_panel)
	button(go_join,"Join squad or Gun Game",func(): subpage(join_panel))
	button(friends_button,"LAN friends",func(): subpage(friends_panel))
	column.add_child(friends_panel)
	friends_panel.setup(self)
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
	setting("Music",music,0,1,0.25)
	if game.has_method("set_music_volume"):
		music.value_changed.connect(game.set_music_volume)
		game.set_music_volume(music.value)
	setting("Look speed",sensitivity,0.5,5,2.6)
	setting("Stick dead zone",deadzone,0.05,0.45,0.16)
	for check in [invert,bumpers]:
		options.add_child(check)
		check.text = "Invert vertical look" if check == invert else "Swap triggers and bumpers"
		check.button_pressed = settings.get_value("pad",check.text,false)
		check.toggled.connect(func(v): store(check.text,v))
	controls.restore(settings,bumpers.button_pressed)
	bumpers.toggled.connect(func(v): controls.swapped = v)
	button(remap,"Edit bindings",open_bindings,options)
	text(Label.new(),options,"Mouse / RS   Look      •      LS   Move\nEsc / Start   Options      •      Online play continues",15)
	build_bindings()
	button(back,"Back",func(): menu(""))
	button(cancel,"Leave",func(): game.leave())
	button(exit_button,"Quit",func(): get_tree().quit())
	menu("")

func build_bindings():
	column.add_child(bindings)
	bindings.add_theme_constant_override("separation",5)
	var title := Label.new()
	text(title,bindings,"CONTROL BINDINGS     /     RELAY 09",18)
	title.modulate = Color("77dce6")
	text(binding_note,bindings,"",15)
	binding_note.modulate = Color("ffbc7e")
	var grid := GridContainer.new()
	bindings.add_child(grid)
	grid.columns = 3
	grid.add_theme_constant_override("h_separation",7)
	grid.add_theme_constant_override("v_separation",2)
	for caption in ["ACTION","KEYS / MOUSE","CONTROLLER"]:
		var label := Label.new()
		text(label,grid,caption,13)
		label.modulate = Color("77dce6")
	for action in Controls.ACTIONS:
		var label := Label.new()
		text(label,grid,Controls.ACTIONS[action],15)
		label.custom_minimum_size.x = 175
		for pad in [false,true]:
			if pad and not Controls.GAMEPAD.has(action):
				var hint := Label.new()
				text(hint,grid,"Left stick" if not action.ends_with("_alt") else "—",14)
				hint.modulate = Color("a4c1cd")
				hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
				continue
			var cell := Button.new()
			button(cell,"",listen.bind(action,pad),grid)
			cell.custom_minimum_size = Vector2(165,25)
			cell.add_theme_font_size_override("font_size",15)
			cell.clip_text = true
			binding_buttons[int(pad)][action] = cell
	var footer := HBoxContainer.new()
	bindings.add_child(footer)
	for item in [["Done",close_bindings],["Restore defaults",reset_bindings]]:
		var control := Button.new()
		button(control,item[0],item[1],footer)
		control.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		control.custom_minimum_size.y = 36
	refresh_bindings()
	bindings.hide()

func refresh_bindings(message := "Choose a binding. Assigning a used input swaps the two actions."):
	binding_note.text = message
	for pad in [false,true]:
		var buttons: Dictionary = binding_buttons[int(pad)]
		for action in buttons:
			buttons[action].text = controls.label_for(action,pad)
			buttons[action].tooltip_text = buttons[action].text

func open_bindings():
	options.hide()
	back.hide()
	heading.hide()
	bindings.show()
	refresh_bindings()
	binding_buttons[int(driven)]["fire"].grab_focus()

func close_bindings():
	listening = ""
	bindings.hide()
	heading.show()
	subpage(options)
	remap.grab_focus()

func reset_bindings():
	controls.restore(ConfigFile.new(),false)
	bumpers.button_pressed = false
	save_bindings("Default bindings restored.")

func save_bindings(message: String):
	controls.save(settings)
	var result := settings.save(settings_path)
	refresh_bindings(message if result==OK else "Controls changed for this session only. Save failed.")

func listen(action: String, pad: bool):
	listening = action
	listening_pad = pad
	binding_buttons[int(pad)][action].text = "Listening…"
	binding_note.text = ("Press a controller button or trigger." if pad else "Press a key or mouse button.")+"   Esc / Start to cancel."

func capture(event: InputEvent):
	var code: int
	if event is InputEventKey and event.pressed and not event.echo:
		if event.keycode==KEY_ESCAPE:
			listening = ""
			refresh_bindings()
			return
		if listening_pad:
			return
		code = event.keycode
	elif event is InputEventJoypadButton and event.pressed:
		if event.button_index==JOY_BUTTON_START:
			listening = ""
			refresh_bindings()
			return
		if not listening_pad:
			return
		code = event.button_index
	elif event is InputEventJoypadMotion and listening_pad and event.axis_value>0.65:
		if event.axis not in [JOY_AXIS_TRIGGER_LEFT,JOY_AXIS_TRIGGER_RIGHT]:
			return
		code = Controls.LT if event.axis==JOY_AXIS_TRIGGER_LEFT else Controls.RT
	elif event is InputEventMouseButton and event.pressed and not listening_pad:
		code = -event.button_index
	else:
		return
	if not controls.valid(code,listening_pad):
		binding_note.text = "Unsupported input. Try another or cancel with Esc / Start."
		return
	var other := controls.bind_input(listening,code,listening_pad)
	var note: String = Controls.ACTIONS[listening]+"  /  "+controls.label_for(listening,listening_pad)
	if other!="":
		note += "      •      "+Controls.ACTIONS[other]+"  /  "+controls.label_for(other,listening_pad)
	listening = ""
	save_bindings(note)

func subpage(page: Control):
	for item in [solo,host,arena_button,go_join,resume,opt_button,cancel,exit_button,status,friends_button]:
		item.hide()
	back.show()
	page.show()
	if page==arena_panel:
		easy.grab_focus()
	elif page==friends_panel:
		heading.hide()
		friends_panel.open()
	elif page==options:
		sensitivity.grab_focus()
	else:
		address.grab_focus()
		address.select_all()

func show_results(round_id: int, rows: Array, squad: bool, arena := false):
	listening = ""
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	hud.hide()
	overlay.hide()
	results.present(round_id,rows,squad,multiplayer.get_unique_id(),arena)

func menu(note: String):
	results.hide()
	listening = ""
	bindings.hide()
	heading.show()
	options.hide()
	join_panel.hide()
	arena_panel.hide()
	friends_panel.hide()
	friends_button.visible = game.active or not game.online
	back.hide()
	exit_button.show()
	opt_button.visible = game.active or not game.online
	status.visible = not note.is_empty()
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	overlay.show()
	hud.hide()
	for control in [solo,host,arena_button,go_join]:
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

var watching := 0
var swap_held := false
var previous_focus := 0

func perspective(mine: Actor) -> Actor:
	var swap := controls.down("swap")
	var cycle := swap and not swap_held and not overlay.visible
	swap_held = swap
	if game.gun_game or not mine.dead:
		watching = 0
		return mine
	var alive := []
	for id in game.players:
		if game.players[id].hp>0:
			alive.append(id)
	if alive.is_empty():
		return mine
	alive.sort()
	if not alive.has(watching):
		watching = alive[0]
	elif cycle:
		watching = alive[(alive.find(watching)+1)%alive.size()]
	return game.players[watching]

func mod_progress(p: Actor, index: int) -> int:
	return p.mods[index].size()+int(not game.gun_game and p.is_evolved(index))

func attach(p: Actor):
	watching = 0
	swap_held = false
	previous_focus = 0
	mod_counts = [mod_progress(p,0),mod_progress(p,1)]
	mod_notice_time = 0.0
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
	current = p.weapon
	current_tier = p.tier
	evolution_glow = null
	knife.use_arena_sword(current==Actor.SWORD)
	if current==Actor.SWORD:
		weapon = null
		hands = null
		return
	weapon = Armory.new()
	weapon.position = Vector3(0.21,-0.215,-0.385)
	camera.add_child(weapon)
	weapon.build(current,current_tier if current else 0)
	if not game.gun_game and p.is_evolved():
		evolution_glow = EvolutionVisual.mount(weapon,current)
	hands = Hands.new(weapon,current)
	flash.light_color = Armory.Plasma.COLORS[current]
	plume = Discharge.part(weapon,Discharge.SHAPE[current],flash.light_color)
	plume.position = Discharge.muzzle(current)
	plume.hide()

func _input(event):
	if results.visible:
		if event.is_action_pressed("ui_cancel") or (event is InputEventJoypadButton and event.button_index==JOY_BUTTON_START and event.pressed):
			get_viewport().set_input_as_handled()
			game.leave()
		return
	if listening!="":
		capture(event)
		get_viewport().set_input_as_handled()
		return
	if event is InputEventJoypadButton or (event is InputEventJoypadMotion and absf(event.axis_value)>deadzone.value):
		driven = true
	elif event is InputEventMouseButton or event is InputEventKey:
		driven = false
	if (event is InputEventKey and event.keycode==KEY_ESCAPE and event.pressed and not event.echo) or (event is InputEventJoypadButton and event.button_index==JOY_BUTTON_START and event.pressed):
		if overlay.visible and bindings.visible:
			close_bindings()
		elif overlay.visible and back.visible:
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
		if p and (p.hp>0 or p.crawling()):
			look(p,event.relative*0.002)

func look(p: Actor,delta: Vector2):
	var scale := (0.26 if current==Actor.SNIPER else 0.56) if aiming else 1.0
	p.rotation.y -= delta.x*scale
	p.pitch = clampf(p.pitch-delta.y*scale,-1.4,1.4)

func stick(device: int,x: JoyAxis,y: JoyAxis) -> Vector2:
	var v := Vector2(Input.get_joy_axis(device,x),Input.get_joy_axis(device,y))
	return v.normalized()*clampf((v.length()-deadzone.value)/(1-deadzone.value),0,1)

func read(p: Actor,dt: float):
	p.move = Vector2.ZERO
	p.buttons = 0
	if overlay.visible or p.dead:
		return
	var pads := Input.get_connected_joypads()
	var pad: int = pads.front() if pads.size() else -1
	var flags := 0
	var fire := controls.down("fire")
	aiming = p.hp>0 and controls.down("aim")
	var low := controls.down("low") or controls.down("low_alt")
	var sprint := controls.down("sprint")
	var interact := controls.down("use")
	var swap := controls.down("swap")
	var reload := controls.down("reload")
	var jump := controls.down("jump")
	var slash := controls.down("knife") or controls.down("knife_alt")
	p.move = Vector2(int(controls.down("right"))-int(controls.down("left")),int(controls.down("back"))-int(controls.down("forward")))
	if pad>=0:
		p.move += stick(pad,JOY_AXIS_LEFT_X,JOY_AXIS_LEFT_Y)
		var right := stick(pad,JOY_AXIS_RIGHT_X,JOY_AXIS_RIGHT_Y)
		if invert.button_pressed:
			right.y *= -1
		look(p,right*dt*sensitivity.value)
	p.move = p.move.limit_length()
	if p.hp<=0:
		return
	flags = int(fire)+2*int(sprint)+4*int(reload)+8*int(interact)+16*int(swap)+32*int(aiming)+64*int(interact)
	flags |= Actor.CROUCH*int(low)+Actor.JUMP*int(jump)+Actor.KNIFE*int(slash)
	flags |= Actor.THROW*int(controls.down("grenade"))
	if input_lock:
		held = flags & game.EDGES
		input_lock = false
	p.buttons = flags & ~(held & game.EDGES)
	held = flags

func rescue_markers(mine: Actor):
	for teammate: Actor in game.players.values():
		if teammate==mine:
			continue
		if teammate.bleed_left<=0:
			if teammate.rescue_sign:
				teammate.rescue_sign.hide()
			continue
		if not teammate.rescue_sign:
			var tag := Label3D.new()
			tag.billboard = BaseMaterial3D.BILLBOARD_ENABLED
			tag.no_depth_test = true
			tag.fixed_size = true
			tag.pixel_size = 0.00145
			tag.font_size = 33
			tag.outline_size = 9
			tag.position = Vector3(0,1.12,0)
			teammate.add_child(tag)
			teammate.rescue_sign = tag
		var signpost := teammate.rescue_sign
		signpost.show()
		signpost.modulate = Color("6fffe5") if teammate.revive_progress>0 else Color("ff9568")
		signpost.text = "+  DOWN   %ds    /    %dm"%[ceili(teammate.bleed_left),roundi(teammate.position.distance_to(mine.position))]

func update_display(p: Actor,dt: float,spectating:=false):
	if game.finished:
		return
	if previous_focus!=p.get_instance_id():
		previous_focus = p.get_instance_id()
		last_shot = p.shots
		last_hit = p.hit
		kick = 0
		marker = 0
		mod_counts = [mod_progress(p,0),mod_progress(p,1)]
		mod_notice_time = 0
	rescue_markers(p)
	var evolved: bool = not game.gun_game and p.is_evolved()
	if current!=p.weapon or current_tier!=p.tier or evolved!=(evolution_glow!=null):
		equip(p)
	var fired := last_shot!=p.shots
	if fired:
		last_shot = p.shots
		kick = 1

	if last_hit!=p.hit:
		last_hit = p.hit
		marker = 0.15
	marker -= dt
	kick = maxf(0,kick-dt*8)
	flash.light_energy = 0.0
	knife.visible = (p.blade_time>0 or p.sword_active) and p.hp>0
	if knife.visible:
		knife.pose(1.0-p.blade_time/Actor.SWING,p.sword_active)
	var ads := not spectating and aiming and p.hp>0 and p.reload_time<=0 and not knife.visible
	camera.fov = lerpf(camera.fov,(24 if current==Actor.SNIPER else 54) if ads else 78,minf(dt*14,1))
	camera.transform = Transform3D(Basis(Vector3.RIGHT,p.pitch),Vector3.UP*(p.eye if p.hp else 0.55))
	if spectating:
		camera.global_transform = p.global_transform*camera.transform
	var lever = game.station.breaker
	lever.pose(game.station.powered,lever.owner_id==multiplayer.get_unique_id(),dt)
	var focus := smoothstep(0,1,lever.reach)
	if focus>0:
		var target := Transform3D(Basis(Vector3.UP,PI)*Basis(Vector3.RIGHT,-0.23),game.Station.BREAKER+Vector3(0,1.53,-1.22))
		camera.global_transform = camera.global_transform.interpolate_with(target,focus)
		camera.fov = lerpf(camera.fov,78,focus)
		knife.visible = false
	reticle.visible = focus<0.1 and p.hp>0
	if current!=Actor.SWORD:
		weapon.visible = focus<0.6 and p.hp>0 and p.blade_time<0.5 and not p.sword_active
		if evolution_glow:
			evolution_glow.emission_energy_multiplier = 0.85 + 2.4*kick
		weapon.show_charge(1.0 if p.infinite_time>0 else float(p.magazines[p.slot])/p.max_magazine(),kick)
		var dest := Vector3(0,-Hands.SIGHT[current],-0.31) if ads else Vector3(0.21,-0.215,-0.385)
		dest.y -= focus*0.7
		dest.y -= 0.48*smoothstep(0.0,0.12,p.blade_time)
		dest.y += 0.005*sin(p.step)
		var progress := 1.0-p.reload_time/p.reload_duration() if p.reload_time>0 else 0.0
		hands.animate(dt,fired,progress,ads,dest,p.slide_left)
		var pulse := smoothstep(0.28,1.0,kick)
		plume.visible = pulse>0.01
		if plume.visible:
			var width: float = Discharge.WIDTH[current]
			if fired:
				plume.rotation.z = 0.0 if current==Actor.BOW else fmod(p.shots*2.4,TAU)
			plume.scale = Vector3.ONE*width*(0.62+0.38*pulse)*(0.44 if ads else 1.0)
			plume.material_override.set_shader_parameter("energy",pulse*(0.27 if ads else 0.85))
			flash.position = weapon.transform*(plume.position+Vector3.FORWARD*0.17)
			flash.omni_range = 3.2+width
			flash.light_energy = pulse*width*(1.65 if ads else 3.5) if weapon.visible else 0.0
	reticle.text = "×" if marker>0 else "+"
	reticle.modulate = Color.ORANGE_RED if marker>0 or p.hurt>Actor.HEAL_DELAY-0.55 else Color.WHITE
	wave.text = "ROUND %02d    /    %d LEFT    •    %d/4"%[game.wave,game.remaining+game.incoming()+game.infected.size(),game.players.size()]
	wave.text += "    /    "+game.Station.ZONES[game.Station.sector(p.position)]
	if game.waiting:
		wave.text = "SQUAD   %d/4    •    "%game.players.size()
		wave.text += controls.label_for("launch",false)+" / "+controls.label_for("launch",true)+" to start" if multiplayer.is_server() else "Waiting for host"
	if game.countdown>0:
		wave.text += "    •    %ds"%ceili(game.countdown)
	boss_status.hide()
	if game.needle_round():
		wave.text += "    /    NEEDLEBACKS"
	elif game.oracle_round():
		for z in game.infected.values():
			if z.eclipse and z.boss_max_hp>0:
				var percent := ceili(100.0*z.hp/z.boss_max_hp)
				boss_status.text = "ECLIPSE ORACLE   /   %d%%"%percent
				if z.eclipse.phase>0:
					boss_status.text += "   /   DUCK"
				boss_status.show()
				break
	elif game.wave>0 and game.wave%5==0:
		wave.text += "    /    SURGE"
	vitals.text = "%d HP    /    %d KILLS\n%d PTS"%[p.hp,p.kills,p.points]
	var stance := "SLIDE" if p.slide_left>0 else ("LOW" if p.crouched else "SPRINT")
	vitals.text += "    /    %s %d%%"%[stance,roundi(p.stamina*25)]
	if p.suited:
		vitals.text += "    /    SUIT"
	vitals.modulate = Color.ORANGE_RED if p.hurt>Actor.HEAL_DELAY-0.6 else Color.WHITE
	field.visible = p.shield>=0
	if field.visible:
		var state := "SHIELD" if p.shield==Actor.SHIELD_CAPACITY else ("RECHARGE IN %ds"%ceili(p.shield_delay) if p.shield_delay>0 else "CHARGING")
		field.text = "%s    %d / %d"%[state,p.shield,Actor.SHIELD_CAPACITY]
		field.modulate = Color("6cf3ff") if p.shield>0 else Color("ffb763")
	var other := 1-p.slot
	var rounds := "RELOADING" if p.reload_time>0 else "%d  /  %d"%[p.magazines[p.slot],p.reserves[p.slot]]
	if p.magazines[p.slot]+p.reserves[p.slot]==0:
		rounds = "OUT OF AMMO"
	if p.infinite_time>0:
		rounds = "UNLIMITED"
	bonus.position.y = 109 if boss_status.visible else 66
	bonus.text = ""
	if p.infinite_time>0:
		bonus.text = "INFINITE AMMO    %ds"%ceili(p.infinite_time)
	if p.sword_time>0:
		if p.infinite_time>0:
			bonus.text += "     /     "
		bonus.text += "PLASMA SWORD    %ds    [%s] Swing"%[ceili(p.sword_time),controls.label_for("fire",driven)]
	if p.max_ammo_notice>0:
		if not bonus.text.is_empty():
			bonus.text += "\n"
		bonus.text += "MAX AMMO   /   SQUAD REFILLED"
	# Compare both slots so a swap on the purchase tick still reports the upgrade.
	mod_notice_time = maxf(0.0,mod_notice_time-dt)
	for i in 2:
		var progress := mod_progress(p,i)
		if progress>mod_counts[i]:
			if progress>Actor.MOD_LIMIT:
				mod_notice = "%s    /    %s"%[p.evolution_name(i),EvolutionVisual.EFFECTS[p.guns[i]]]
			else:
				mod_notice = "%s    /    %s"%[Actor.GUNS[p.guns[i]][0],Actor.MOD_DETAILS[p.mods[i].back()]]
			mod_notice_time = 3.0
		mod_counts[i] = progress
	if mod_notice_time>0:
		if not bonus.text.is_empty():
			bonus.text += "\n"
		bonus.text += mod_notice
	bonus.visible = p.hp>0 and not bonus.text.is_empty()
	ammo.text = "%d    %s    %s\n%s"%[p.slot+1,Actor.WEAPONS[current][0],Actor.TIERS[p.tier],rounds]
	ammo.modulate = Actor.TINTS[p.tier] if current else Color.WHITE
	if evolved:
		ammo.text = "%d    %s\n%s"%[p.slot+1,p.evolution_name(),rounds]
		ammo.modulate = Armory.Plasma.COLORS[current]
	reserve.position.y = 90
	if not p.mods[p.slot].is_empty() and p.sword_time<=0:
		var tags := PackedStringArray()
		for installed in p.mods[p.slot]:
			tags.append(Actor.MOD_TAGS[installed])
		ammo.text += "\n"+"  •  ".join(tags)
		reserve.position.y = 118
	if p.sword_time>0:
		ammo.text = "PLASMA SWORD\nReturns to "+(p.evolution_name() if evolved else Actor.WEAPONS[current][0])
		ammo.modulate = Color("83eaff")
	reserve.text = "%d    EMPTY"%[other+1]
	reserve.modulate = Color("b1c1ce")
	if p.guns[other]>=0:
		reserve.text = "[%s]    %d    %s    %d/%d"%[controls.label_for("swap",driven),other+1,Actor.GUNS[p.guns[other]][0],p.magazines[other],p.reserves[other]]
		reserve.modulate = Actor.TINTS[Actor.RARITY[p.guns[other]]]
		if not game.gun_game and p.is_evolved(other):
			reserve.text = "[%s]  %s  %d/%d"%[controls.label_for("swap",driven),p.evolution_name(other),p.magazines[other],p.reserves[other]]
			reserve.modulate = Armory.Plasma.COLORS[p.guns[other]]
	equipment.visible = p.grenades>=0 and not p.dead
	if equipment.visible:
		equipment.position.y = reserve.position.y+40
		var binding := "" if spectating else "["+controls.label_for("grenade",driven)+"]  "
		equipment.text = binding+"CYBER    %d / %d"%[p.grenades,Actor.GRENADE_CAP]
		equipment.modulate = Color("74e6ff") if p.grenades>0 else Color("a5aebe")
	ammo.visible = not p.dead
	reserve.visible = p.sword_time<=0 and not p.dead
	prompt.text = ""
	prompt.modulate = Color.WHITE
	var key := "["+controls.label_for("use",driven)+"]  "
	if game.gun_game:
		var leader := 0
		for rival in game.players.values():
			leader = maxi(leader,rival.weapon)
		wave.text = "GUN GAME    /    Stage %d/%d    /    Leader %d    /    %s"%[p.weapon+1,Actor.WEAPONS.size(),leader+1,game.Station.ZONES[game.Station.sector(p.position)]]
		vitals.text = "%d HP    /    %d KILLS    /    %d DEATHS"%[p.hp,p.kills,p.deaths]
		ammo.text = "%s    /    %d of %d"%[Actor.WEAPONS[current][0],p.magazines[0],p.max_magazine()]
		if p.reload_time>0:
			ammo.text += "    RELOADING"
		reserve.text = "Next   /   "+Actor.WEAPONS[current+1][0] if current+1<Actor.WEAPONS.size() else "FINAL WEAPON"
		if current==Actor.SWORD:
			ammo.text = "SUNDERING   /   PLASMA SWORD"
			reserve.text = "[%s] Swing    /    50 damage"%controls.label_for("fire",driven)
		elif current==Actor.BOW and p.reload_time>0:
			ammo.text = "ARCSTRING    /    DRAWING"
		if game.waiting:
			prompt.text = "Waiting for another player"
			if game.players.size()>1:
				prompt.text = controls.label_for("launch",false)+" / "+controls.label_for("launch",true)+" to start" if multiplayer.is_server() else "Waiting for host"
			wave.text = "GUN GAME   /   %d of 4 players"%game.players.size()
		elif game.countdown>0:
			prompt.text = "One kill per weapon    /    %d"%ceili(game.countdown)
		elif p.dead:
			prompt.text = "Respawning in %ds"%ceili(p.bleed_left)
		elif game.players.size()<2:
			prompt.text = "Waiting for another player"
		prompt.visible = not prompt.text.is_empty()
		return
	game.station.show_price(p.refill_price())
	if game.Station.sector(p.position)==6:
		game.station.show_bench(p.guns[p.slot])
	game.station.outfitter.preview(p.offer)
	var shop: int = game.station_near(p)
	var gate: int = game.gate_near(p)
	var vent: int = game.vent_near(p)
	var ally: Actor = game.ally_near(p)
	if spectating:
		prompt.text = "SPECTATING    %s    •    Return next round"%p.callsign
		if game.players.size()>2:
			prompt.text += "    [%s] Next"%controls.label_for("swap",driven)
		prompt.modulate = Color.AQUAMARINE
	elif p.dead:
		prompt.text = "BLED OUT    /    Return next round with Pip-9"
		prompt.modulate = Color.SALMON
	elif p.hp<=0:
		prompt.text = "DOWN    /    %ds left    •    Crawl to cover"%ceili(p.bleed_left)
		prompt.modulate = Color.SALMON
		if p.revive_progress>0:
			prompt.text += "\nReviving    %d%%"%floori(100*p.revive_progress/game.REVIVE_SECONDS)
			prompt.modulate = Color.AQUAMARINE
	elif ally:
		if ally.revive_progress>0:
			prompt.text = "Reviving    %d%%    /    %ds left"%[floori(100*ally.revive_progress/game.REVIVE_SECONDS),ceili(ally.bleed_left)]
			prompt.modulate = Color.AQUAMARINE
		else:
			prompt.text = "Hold "+key+"Revive teammate    •    %ds"%int(game.REVIVE_SECONDS)
	elif game.station.at_breaker(p.position):
		if lever.owner_id:
			prompt.text = "PULLING BREAKER    /    %d%%"%roundi(100*lever.elapsed/lever.DURATION)
		elif game.station.facing_breaker(p):
			prompt.text = "Hold "+key+"Pull breaker down"
		else:
			prompt.text = "Face the breaker from in front"
	elif game.station.at_locker(p.position):
		prompt.text = "PRESSURE SUIT   /   EQUIPPED" if p.suited else key+"Equip pressure suit   •   FREE"
		prompt.modulate = Color.AQUAMARINE
	elif not p.suited and game.station.at_airlock(p.position) and gate<0:
		prompt.text = "AIRLOCK   /   Equip a free pressure suit at the locker"
		prompt.modulate = Color.SALMON
	elif game.station.at_bench(p.position):
		if p.sword_time>0:
			prompt.text = "MOD BENCH   /   Wait for your gun to return"
		elif evolved:
			prompt.text = "%s   /   EVOLVED\n%s"%[p.evolution_name(),EvolutionVisual.EFFECTS[current]]
			prompt.modulate = Armory.Plasma.COLORS[current]
		elif p.mods[p.slot].size()>=Actor.MOD_LIMIT:
			prompt.text = key+"Evolve into %s    •    %d PTS\n%s"%[p.evolution_name(),Actor.EVOLUTION_COST,EvolutionVisual.EFFECTS[current]]
			prompt.modulate = Color.SALMON if p.points<Actor.EVOLUTION_COST else Color.AQUAMARINE
		else:
			prompt.text = key+"Random mod for %s    •    %d PTS"%[Actor.WEAPONS[current][0],p.mod_price()]
			prompt.text += "\n%d/3 installed    /    Evolution unlocks at 3/3"%p.mods[p.slot].size()
			prompt.modulate = Color.SALMON if p.points<p.mod_price() else Color.AQUAMARINE
	elif game.station.at_shields(p.position):
		if p.shield>=0:
			prompt.text = "PLASMA SHIELD   /   EQUIPPED"
		elif not game.station.powered:
			prompt.text = "OFFLINE   /   Restore the grid in Power Hall"
		else:
			prompt.text = key+"Plasma shield   •   +%d   /   %d PTS"%[Actor.SHIELD_CAPACITY,game.Station.SHIELD_PRICE]
			prompt.modulate = Color.SALMON if p.points<game.Station.SHIELD_PRICE else Color.AQUAMARINE
	elif shop==2 and not game.station.powered:
		prompt.text = "OFFLINE   /   Restore the grid in Power Hall"
	elif gate>=0:
		var destination := gate+1
		if gate>=5 and p.position.z>game.Station.GATES[gate].z:
			destination = 2 if gate==5 else 4
		prompt.text = key+"Unlock "+game.Station.ZONES[destination]+"   /   %d PTS"%game.station.door_price()
		prompt.modulate = Color.SALMON if p.points<game.station.door_price() else Color.AQUAMARINE
	elif not (game.station.opened & 2) and p.position.distance_to(game.Station.GATES[5])<2.4:
		prompt.text = "Open Radar Ops from Watch Floor first"
	elif not (game.station.opened & 8) and p.position.distance_to(game.Station.GATES[6])<2.4:
		prompt.text = "Open Power Hall from Watch Floor first"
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
	elif shop==2 and p.offer==Actor.CYBER:
		prompt.text = key+"Cyber Grenades ×2    •    950 PTS\nPermanent equipment slot    /    Max Ammo refills"
		prompt.modulate = Color.SALMON if p.points<950 else Actor.TINTS[p.quality]
	elif shop==2:
		prompt.text = key+"%s %s   •   950 PTS"%[Actor.TIERS[p.quality],Actor.GUNS[p.offer][0]]
	elif shop>=0 and p.wall_slot(shop)>=0:
		refill_prompt(p,p.wall_slot(shop),key)
	elif shop>=0:
		prompt.text = key+"%s %s   •   %d PTS"%[Actor.TIERS[Actor.RARITY[shop+1]],Actor.GUNS[shop+1][0],[650,800][shop]]
	if not spectating and shop>=0 and not (shop==2 and p.offer==Actor.CYBER) and (shop==2 or p.wall_slot(shop)<0) and (shop!=2 or game.station.powered) and not game.ally_near(p) and p.hp>0:
		if p.guns[other]>=0:
			prompt.text += "\nReplaces %s in slot %d"%[Actor.WEAPONS[current][0],p.slot+1]
		else:
			prompt.text += "\nFills slot %d"%[other+1]
		if p.points<[650,800,950][shop]:
			prompt.modulate = Color.SALMON
		else:
			prompt.modulate = Actor.TINTS[p.quality if shop==2 else Actor.RARITY[shop+1]]

	# Keep the vending hologram unobstructed while inspecting an offer.
	prompt.position.y = hud.size.y-112.0 if shop==2 and p.hp>0 and not spectating else hud.size.y*0.5+80.0
	prompt.visible = not prompt.text.is_empty() and focus==0

func refill_prompt(p: Actor,slot: int,key: String):
	var spec: Array = Actor.GUNS[p.guns[slot]]
	var missing: int = p.max_reserve(slot)-p.reserves[slot]
	if missing<=0:
		prompt.text = "%s   /   RESERVE FULL"%spec[0]
	else:
		prompt.text = key+"%s ammo   +%d   •   %d PTS"%[spec[0],missing,p.refill_price()]
		prompt.modulate = Color.AQUAMARINE if p.points>=p.refill_price() else Color.SALMON

func set_volume(value: float):
	AudioServer.set_bus_mute(0,value<=0)
	AudioServer.set_bus_volume_db(0,linear_to_db(maxf(value,0.001)))
