extends VBoxContainer

const AQUA := Color("77dce6")
const AMBER := Color("ffab64")
const DIM := Color("b0c7d1")
var view
var social
var editor := VBoxContainer.new()
var nickname := LineEdit.new()
var network := OptionButton.new()
var save := Button.new()
var directory := VBoxContainer.new()
var identity := Label.new()
var my_code := LineEdit.new()
var other_code := LineEdit.new()
var note := Label.new()
var rows := VBoxContainer.new()
var copy := Button.new()
var edit_cancel := Button.new()
var confirming := ""

func caption(parent: Control, title: String, color:=AQUA, size:=15) -> Label:
	var label := Label.new()
	view.text(label,parent,title,size)
	label.modulate = color
	return label

func strip(parent: Control) -> HBoxContainer:
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation",7)
	parent.add_child(row)
	return row

func action(parent: Control, title: String, callback: Callable, control:=Button.new()) -> Button:
	view.button(control,title,callback,parent)
	control.add_theme_font_size_override("font_size",16)
	control.custom_minimum_size.y = 35
	control.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	return control

func entry(parent: Control, field: LineEdit, hint: String):
	parent.add_child(field)
	field.placeholder_text = hint
	field.custom_minimum_size.y = 38
	field.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	field.clear_button_enabled = true

func setup(display):
	view = display
	social = view.game.social
	custom_minimum_size.x = 500
	add_theme_constant_override("separation",8)
	caption(self,"//   RELAY  09    •    SQUAD NETWORK")
	caption(self,"LAN friends",Color.WHITE,32)
	caption(self,"Both players need to be on the same trusted local network.",DIM,14)
	view.text(note,self,"",15)
	note.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	view.plate(note,AMBER)
	add_child(editor)
	editor.add_theme_constant_override("separation",8)
	caption(editor,"LOCAL PROFILE    /    DISPLAY NAME")
	entry(editor,nickname,"Your callsign")
	nickname.max_length = 20
	caption(editor,"YOUR NETWORK ADDRESS")
	editor.add_child(network)
	network.custom_minimum_size.y = 38
	caption(editor,"Choose your local address. Your profile stays on this device.",DIM,14)
	var controls := strip(editor)
	action(controls,"Sign in",save_profile,save)
	action(controls,"Refresh IPs",refresh_addresses)
	action(controls,"Cancel",open,edit_cancel)
	add_child(directory)
	directory.add_theme_constant_override("separation",7)
	view.text(identity,directory,"",17)
	identity.modulate = AQUA
	var tools := strip(directory)
	action(tools,"Edit profile",edit_profile)
	action(tools,"Sign out",sign_out)
	caption(directory,"YOUR CODE    /    Includes your IP and device ID. Share privately.",DIM,13)
	var code_row := strip(directory)
	entry(code_row,my_code,"")
	my_code.editable = false
	my_code.clear_button_enabled = false
	my_code.custom_minimum_size.x = 348
	action(code_row,"Copy",copy_code,copy)
	var add_row := strip(directory)
	entry(add_row,other_code,"Paste a friend code")
	other_code.custom_minimum_size.x = 348
	other_code.text_submitted.connect(func(_value): send_request())
	action(add_row,"Add friend",send_request)
	directory.add_child(rows)
	rows.add_theme_constant_override("separation",6)
	social.changed.connect(refresh)
	hide()
	badge()

func badge():
	var label := "LAN friends"
	if social.incoming:
		label += "   •   Requests %d"%social.incoming.size()
	view.friends_button.text = label

func open():
	confirming = ""
	show()
	if social.signed_in:
		editor.hide()
		directory.show()
		refresh()
		copy.grab_focus()
	else:
		edit_profile()

func edit_profile():
	directory.hide()
	editor.show()
	nickname.text = social.name_tag if social.signed_in else social.prefill_name
	save.text = "Save profile" if social.signed_in else "Sign in"
	edit_cancel.visible = social.signed_in
	refresh_addresses()
	nickname.grab_focus()

func refresh_addresses():
	var selected: String = social.address if social.signed_in else social.prefill_address
	network.clear()
	for ip in social.addresses():
		network.add_item(ip)
		if ip==selected:
			network.select(network.item_count-1)
	save.disabled = network.item_count==0
	message("No LAN address found. Connect to your local network and refresh." if save.disabled else social.notice)

func message(value: String):
	note.text = value
	note.visible = not value.is_empty()

func save_profile():
	if network.selected<0 or nickname.text.strip_edges().is_empty():
		message("Enter a callsign and choose an address.")
		return
	social.sign_in(nickname.text.strip_edges(),network.get_item_text(network.selected))
	if social.signed_in:
		open()

func sign_out():
	other_code.clear()
	my_code.clear()
	social.sign_out()
	open()

func copy_code():
	DisplayServer.clipboard_set(social.code)
	message("Code copied. Share it only with trusted friends.")

func send_request():
	var value := other_code.text.strip_edges()
	if value.is_empty():
		message("Paste your friend’s code first.")
		return
	var before: int = social.outgoing.size()
	social.request_friend(value)
	if social.outgoing.size()>before:
		other_code.clear()

func remove(id: String):
	confirming = ""
	social.remove_friend(id)

func confirm(id: String):
	confirming = id
	refresh()

func contact(id: String, title: String, color: Color) -> HBoxContainer:
	var row := strip(rows)
	row.set_meta("peer",id)
	var label := caption(row,title,color,16)
	label.custom_minimum_size.x = 249
	label.clip_text = true
	label.tooltip_text = title
	return row

func refresh():
	badge()
	if not visible or not view.overlay.visible:
		return
	message(social.notice)
	if editor.visible:
		return
	identity.text = "%s    /    %s"%[social.name_tag,social.address]
	if my_code.text!=social.code:
		my_code.text = social.code
	var focused := get_viewport().gui_get_focus_owner()
	var focus_peer := ""
	var focus_index := -1
	if focused and rows.is_ancestor_of(focused):
		focus_peer = focused.get_parent().get_meta("peer","")
		focus_index = focused.get_index()
	for child in rows.get_children():
		rows.remove_child(child)
		child.queue_free()
	if social.incoming or social.outgoing:
		caption(rows,"FRIEND REQUESTS",AMBER)
		for id in social.incoming:
			var row := contact(id,social.incoming[id],Color.WHITE)
			action(row,"Accept",social.respond.bind(id,true))
			action(row,"Decline",social.respond.bind(id,false))
		for id in social.outgoing:
			var row := contact(id,social.outgoing[id]+"   /   Sent",DIM)
			action(row,"Cancel request",social.remove_friend.bind(id))
	caption(rows,"FRIENDS    /    %d"%social.friends.size())
	if social.friends.is_empty():
		caption(rows,"Accepted friends will appear here.",DIM,14)
	for id in social.friends:
		var person: Dictionary = social.friends[id]
		var state := "Online" if person.online else "Offline"
		var row := contact(id,state+"   /   "+person.name,AQUA if person.online else DIM)
		if confirming==id:
			action(row,"Confirm",remove.bind(id))
			action(row,"Keep",confirm.bind(""))
		else:
			if person.online:
				action(row,"Copy IP",copy_ip.bind(person.ip))
			action(row,"Remove",confirm.bind(id))
	# If a request arrives while navigating, keep focus on the same person.
	if focus_index>=0:
		for row in rows.get_children():
			if row.get_meta("peer","")==focus_peer and focus_index<row.get_child_count():
				var button := row.get_child(focus_index) as Button
				if button and not button.disabled:
					button.grab_focus()
					return
		copy.grab_focus()

func copy_ip(ip: String):
	DisplayServer.clipboard_set(ip)
	message("Address copied. Paste in Join squad if this friend is hosting.")
