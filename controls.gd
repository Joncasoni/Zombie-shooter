extends RefCounted

# Positive keycodes and negative mouse buttons occupy the desktop column.
# The pad column uses button indices, plus two dedicated trigger codes.
const LT := 100
const RT := 101
const MOUSE := {-1:"Mouse 1", -2:"Mouse 2", -3:"Middle mouse", -8:"Mouse 4", -9:"Mouse 5"}
const PAD := {
	JOY_BUTTON_A:"A", JOY_BUTTON_B:"B", JOY_BUTTON_X:"X", JOY_BUTTON_Y:"Y",
	JOY_BUTTON_BACK:"View", JOY_BUTTON_LEFT_STICK:"L3", JOY_BUTTON_RIGHT_STICK:"R3",
	JOY_BUTTON_LEFT_SHOULDER:"LB", JOY_BUTTON_RIGHT_SHOULDER:"RB", LT:"LT", RT:"RT",
	JOY_BUTTON_DPAD_UP:"D-pad up", JOY_BUTTON_DPAD_DOWN:"D-pad down",
	JOY_BUTTON_DPAD_LEFT:"D-pad left", JOY_BUTTON_DPAD_RIGHT:"D-pad right"
}
const ACTIONS := {
	"fire":"Fire", "aim":"Aim", "reload":"Reload", "swap":"Switch weapon",
	"use":"Interact / repair", "knife":"Cyber knife", "jump":"Jump",
	"sprint":"Sprint", "low":"Crouch / slide", "launch":"Start squad",
	"forward":"Move forward", "back":"Move back", "left":"Move left", "right":"Move right",
	"low_alt":"Crouch (alternate)", "knife_alt":"Knife (alternate)", "grenade":"Cyber grenade"
}
const DESKTOP := {
	"fire":-MOUSE_BUTTON_LEFT, "aim":-MOUSE_BUTTON_RIGHT, "reload":KEY_R,
	"swap":KEY_Q, "use":KEY_E, "knife":KEY_V, "jump":KEY_SPACE, "sprint":KEY_SHIFT,
	"low":KEY_C, "launch":KEY_F, "forward":KEY_W, "back":KEY_S, "left":KEY_A,
	"right":KEY_D, "low_alt":KEY_CTRL, "knife_alt":-MOUSE_BUTTON_MIDDLE, "grenade":KEY_G
}
const GAMEPAD := {
	"fire":RT, "aim":LT, "reload":JOY_BUTTON_B, "swap":JOY_BUTTON_Y, "use":JOY_BUTTON_X,
	"knife":JOY_BUTTON_RIGHT_STICK, "jump":JOY_BUTTON_A, "sprint":JOY_BUTTON_LEFT_STICK,
	"low":JOY_BUTTON_LEFT_SHOULDER, "launch":JOY_BUTTON_DPAD_UP, "grenade":JOY_BUTTON_DPAD_RIGHT
}
const SWAP := {
	LT:JOY_BUTTON_LEFT_SHOULDER, JOY_BUTTON_LEFT_SHOULDER:LT,
	RT:JOY_BUTTON_RIGHT_SHOULDER, JOY_BUTTON_RIGHT_SHOULDER:RT
}
var desktop := DESKTOP.duplicate()
var pad := GAMEPAD.duplicate()
var swapped := false

func restore(config: ConfigFile, swapped_shoulders: bool):
	swapped = swapped_shoulders
	desktop = load_column(config,"desktop",DESKTOP,false)
	pad = load_column(config,"gamepad",GAMEPAD,true)

func load_column(config: ConfigFile, section: String, defaults: Dictionary, controller: bool) -> Dictionary:
	var result := {}
	for action in defaults:
		var value = config.get_value(section, action, defaults[action])
		# Preserve older custom layouts that already used G or D-pad right.
		if action=="grenade" and not config.has_section_key(section,action) and result.find_key(value)!=null:
			for spare in (PAD.keys() if controller else [KEY_G,KEY_H,KEY_T,KEY_B,KEY_Z,KEY_X,KEY_F,KEY_E,KEY_Q,KEY_R,KEY_V,KEY_C,KEY_W,KEY_A,KEY_S,KEY_D,KEY_SHIFT,KEY_CTRL,KEY_SPACE]):
				if result.find_key(spare)==null:
					value = spare
					break
		if typeof(value)!=TYPE_INT or not valid(value,controller) or result.find_key(value)!=null:
			return defaults.duplicate()
		result[action] = value
	return result

func save(config: ConfigFile):
	for action in desktop:
		config.set_value("desktop",action,desktop[action])
	for action in pad:
		config.set_value("gamepad",action,pad[action])

func valid(code: int, controller: bool) -> bool:
	if controller:
		return PAD.has(code)
	return MOUSE.has(code) or (code>0 and code!=KEY_ESCAPE and code<KEY_UNKNOWN and not OS.get_keycode_string(code).is_empty())

func shoulder(code: int) -> int:
	return SWAP.get(code,code) if swapped else code

# Swap occupied bindings so no action loses its last available button.
func bind_input(action: String, code: int, controller: bool) -> String:
	var column := pad if controller else desktop
	if not column.has(action) or not valid(code,controller):
		return ""
	if controller:
		code = shoulder(code)
	var other = column.find_key(code)
	if other!=null and other!=action:
		column[other] = column[action]
	column[action] = code
	return other if other!=null and other!=action else ""

func label_for(action: String, controller: bool) -> String:
	if controller:
		return PAD[shoulder(pad[action])]
	var code: int = desktop[action]
	return MOUSE[code] if code<0 else OS.get_keycode_string(code)

func down(action: String) -> bool:
	var code: int = desktop[action]
	if Input.is_mouse_button_pressed(-code) if code<0 else Input.is_key_pressed(code):
		return true
	if not pad.has(action):
		return false
	var button := shoulder(pad[action])
	for device in Input.get_connected_joypads():
		if button==RT or button==LT:
			if Input.get_joy_axis(device,JOY_AXIS_TRIGGER_RIGHT if button==RT else JOY_AXIS_TRIGGER_LEFT)>0.36:
				return true
		elif Input.is_joy_button_pressed(device,button):
			return true
	return false
