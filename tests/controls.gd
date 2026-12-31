extends SceneTree

const Controls = preload("res://controls.gd")
var failures := 0

func _initialize():
	run.call_deferred()

func check(ok: bool, label: String):
	if not ok:
		failures += 1
		printerr("FAIL ",label)

func key(code: Key, pressed: bool):
	var e := InputEventKey.new()
	e.keycode = code
	e.pressed = pressed
	Input.parse_input_event(e)
	Input.flush_buffered_events()

func run():
	var g = load("res://main.tscn").instantiate()
	root.add_child(g)
	var view = g.view
	var map = view.controls
	# Isolate tests from the player's saved controls.
	view.settings_path = "user://controls-test-%d.cfg"%OS.get_process_id()
	view.subpage(view.options)
	view.open_bindings()
	view.reset_bindings()
	check(map.label_for("fire",true)=="RT" and map.label_for("use",false)=="E","defaults")
	view.listen("use",false)
	key(KEY_R,true)
	await process_frame
	key(KEY_R,false)
	check(map.label_for("use",false)=="R" and map.label_for("reload",false)=="E","occupied key swaps")
	view.listen("fire",true)
	var trigger := InputEventJoypadMotion.new()
	trigger.axis = JOY_AXIS_TRIGGER_LEFT
	trigger.axis_value = 0.9
	view.capture(trigger)
	check(map.label_for("fire",true)=="LT" and map.label_for("aim",true)=="RT","trigger swap")
	view.bumpers.button_pressed = true
	check(map.label_for("fire",true)=="LB","bumper preset")
	view.listen("jump",true)
	var press := InputEventJoypadButton.new()
	press.pressed = true
	press.button_index = JOY_BUTTON_B
	view.capture(press)
	check(map.label_for("jump",true)=="B" and map.label_for("reload",true)=="A","pad swap")
	view.listen("jump",false)
	var mouse := InputEventMouseButton.new()
	mouse.button_index = MOUSE_BUTTON_XBUTTON1
	mouse.pressed = true
	view.capture(mouse)
	check(map.label_for("jump",false)=="Mouse 4","mouse button")
	view.listen("use",false)
	key(KEY_ESCAPE,true)
	await process_frame
	key(KEY_ESCAPE,false)
	check(view.bindings.visible and view.listening=="" and map.label_for("use",false)=="R","cancel capture")
	view.music.value = 0.42
	var cfg := ConfigFile.new()
	check(cfg.load(view.settings_path)==OK and is_equal_approx(cfg.get_value("pad","Music",0.0),0.42),"music setting saved")
	var copy := Controls.new()
	copy.restore(cfg,cfg.get_value("pad","Swap triggers and bumpers",false))
	check(map.desktop==copy.desktop and map.pad==copy.pad and map.swapped==copy.swapped,"bindings persist")
	view.close_bindings()
	g.begin("solo")
	await physics_frame
	key(KEY_R,true)
	await physics_frame
	view.read(g.players[1],0.016)
	check(bool(g.players[1].buttons & g.REPAIR) and not bool(g.players[1].buttons & g.RELOAD),"remapped interaction in game")
	key(KEY_R,false)
	view.reset_bindings()
	check(map.desktop==Controls.DESKTOP and map.pad==Controls.GAMEPAD and not map.swapped,"restore defaults")
	g.leave()
	DirAccess.remove_absolute(ProjectSettings.globalize_path(view.settings_path))
	print("Control failures: ",failures)
	g.queue_free()
	await create_timer(0.25).timeout
	quit(1 if failures else 0)
