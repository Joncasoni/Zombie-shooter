extends Control

signal closed

const ICE := Color("75e3ec")
const LIGHT := Color("edf6fa")
const DIM := Color("aac2ce")
const AMBER := Color("ffad65")
var sheet := VBoxContainer.new()
var scroll := ScrollContainer.new()
var leave: Button

func _ready():
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var scene := TextureRect.new()
	scene.texture = preload("res://art/relay.webp")
	scene.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	scene.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	scene.modulate = Color("687581")
	add_child(scene)
	scene.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(scroll)
	scroll.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	scroll.follow_focus = true
	var center := CenterContainer.new()
	scroll.add_child(center)
	center.size_flags_horizontal = SIZE_EXPAND_FILL
	center.size_flags_vertical = SIZE_EXPAND_FILL
	var panel := PanelContainer.new()
	center.add_child(panel)
	panel.add_theme_stylebox_override("panel",frame(Color("06131df2"),ICE,3,24))
	panel.add_child(sheet)
	sheet.add_theme_constant_override("separation",9)

func frame(fill: Color, edge: Color, thickness: int, space: int) -> StyleBoxFlat:
	var box := StyleBoxFlat.new()
	box.bg_color = fill
	box.border_color = edge
	box.border_width_left = thickness
	box.set_content_margin_all(space)
	return box

func caption(parent: Control, value: String, size: int, color: Color, width:=0) -> Label:
	var label := Label.new()
	parent.add_child(label)
	label.text = value
	label.add_theme_font_size_override("font_size",size)
	label.add_theme_color_override("font_color",color)
	label.custom_minimum_size.x = width
	label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	return label

func line(values: Array, header: bool, mine: bool):
	var panel := PanelContainer.new()
	sheet.add_child(panel)
	var fill := Color("103743") if mine else Color("102432")
	panel.add_theme_stylebox_override("panel",frame(Color.TRANSPARENT if header else fill,ICE if mine else fill,3,9))
	var row := HBoxContainer.new()
	panel.add_child(row)
	row.add_theme_constant_override("separation",0)
	for i in values.size():
		var tint := DIM if header else (ICE if mine else LIGHT)
		var label := caption(row,str(values[i]),13 if header else 18,tint,204 if i==0 else 94)
		if i==0:
			label.clip_text = true
			label.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
			label.tooltip_text = str(values[i])
		else:
			label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER

func present(round_id: int, rows: Array, squad: bool, local_id: int, arena := false):
	for child in sheet.get_children():
		sheet.remove_child(child)
		child.queue_free()
	if arena:
		rows.sort_custom(func(a,b): return a[6]>b[6] if a[6]!=b[6] else a[2]>b[2])
		caption(sheet,"RELAY 09   /   GUN GAME",14,ICE)
		caption(sheet,"VICTORY" if rows[0][0]==local_id else rows[0][1]+" WINS",32,LIGHT)
		line(["PLAYER","CLEARED","KILLS","DEATHS"],true,false)
		for record in rows:
			var mine: bool = record[0]==local_id
			line([("YOU   /   " if mine else "")+record[1],record[6],record[2],record[5]],false,mine)
	else:
		caption(sheet,"RELAY  09     /     AFTER ACTION     •     "+("SQUAD" if squad else "SOLO"),14,ICE)
		caption(sheet,"SQUAD LOST" if squad else "SIGNAL LOST",42,LIGHT)
		if squad:
			var total := 0
			for record in rows:
				total += record[2]
			caption(sheet,"ROUND  %02d       /       %d  TEAM KILLS"%[round_id,total],18,AMBER)
			line(["PLAYER","KILLS","REVIVES","DOWNS","DEATHS"],true,false)
			for record in rows:
				var mine: bool = record[0]==local_id
				var tag := ("YOU   /   " if mine else "")+str(record[1])
				line([tag,record[2],record[3],record[4],record[5]],false,mine)
			caption(sheet,"Deaths count bleed-outs. A rescue counts for the player who completes it.",13,DIM)
		else:
			var metrics := HBoxContainer.new()
			sheet.add_child(metrics)
			metrics.add_theme_constant_override("separation",12)
			for item in [["ROUND REACHED",round_id],["KILLS",rows[0][2]]]:
				var card := PanelContainer.new()
				metrics.add_child(card)
				card.add_theme_stylebox_override("panel",frame(Color("102432"),ICE,0,16))
				var stack := VBoxContainer.new()
				card.add_child(stack)
				caption(stack,item[0],14,DIM,172)
				caption(stack,str(item[1]),40,AMBER)
	leave = Button.new()
	sheet.add_child(leave)
	leave.text = "Return to main menu"
	leave.custom_minimum_size.y = 44
	leave.add_theme_font_size_override("font_size",17)
	leave.add_theme_stylebox_override("normal",frame(Color("174255"),ICE,3,8))
	for state in ["hover","pressed","focus"]:
		leave.add_theme_stylebox_override(state,frame(Color("235266"),AMBER,3,8))
	leave.pressed.connect(func(): closed.emit())
	show()
	leave.grab_focus()
