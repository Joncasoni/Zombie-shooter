extends Node

# A local identity, not a central account. Only send to addresses explicitly
# exchanged by players. Never open this port to the public internet.
signal changed
const PORT := 24681
const LIMIT := 48
var socket := PacketPeerUDP.new()
var signed_in := false
var name_tag := ""
var address := ""
var code := ""
var notice := ""
var prefill_name := ""
var prefill_address := ""
var friends := {}
var incoming := {}
var outgoing := {}
var contacts := {}
var storage: String
var port: int
var testing: bool
var key := CryptoKey.new()
var crypto := Crypto.new()
var public_key := ""
var identity := ""
var replay := {}
var refresh_in := 0.0

func _init(path:="user://lan_profile.cfg",listen_port:=PORT,loopback:=false):
	storage = path
	port = listen_port
	testing = loopback

func _ready():
	var config := ConfigFile.new()
	if config.load(storage)!=OK:
		return
	prefill_name = config.get_value("profile","callsign","")
	prefill_address = config.get_value("profile","ip","")
	if key.load_from_string(config.get_value("profile","key",""))!=OK:
		status("Could not load your device profile.")
		return
	public_key = key.save_to_string(true)
	identity = public_key.sha256_text().left(16)
	contacts = config.get_value("profile","contacts",{})
	if config.get_value("profile","enabled",false):
		sign_in(prefill_name,prefill_address)

func private_ip(ip: String) -> bool:
	if testing:
		return ip=="127.0.0.1"
	if not ip.is_valid_ip_address() or ":" in ip:
		return false
	var parts := ip.split(".")
	return parts.size()==4 and (ip.begins_with("192.168.") or ip.begins_with("10.") or (parts[0]=="172" and int(parts[1])>=16 and int(parts[1])<=31))

func addresses() -> Array[String]:
	var ips: Array[String] = []
	if testing:
		return ["127.0.0.1"]
	for ip in IP.get_local_addresses():
		if private_ip(ip) and ip not in ips:
			ips.append(ip)
	return ips

func status(message: String):
	notice = message
	changed.emit()

func save():
	var config := ConfigFile.new()
	config.set_value("profile","callsign",prefill_name)
	config.set_value("profile","ip",prefill_address)
	config.set_value("profile","enabled",signed_in)
	config.set_value("profile","key",key.save_to_string())
	config.set_value("profile","contacts",contacts)
	if config.save(storage)!=OK:
		notice = "Unable to save the profile on this computer."

func valid_name(value: String) -> bool:
	return value.length() in range(1,21) and value.validate_node_name()==value and value.strip_edges()==value and value==value.strip_escapes()

func sign_in(nickname: String, ip: String):
	if not valid_name(nickname):
		status("Choose 1–20 characters without special punctuation.")
		return
	if ip not in addresses():
		status("Select a current LAN address.")
		return
	if not signed_in or ip!=address:
		var next := PacketPeerUDP.new()
		if next.bind(port,ip)!=OK:
			status("Could not open the LAN friends port. Is another copy running?")
			return
		if signed_in:
			broadcast_to_friends("bye")
			socket.close()
		socket = next
	if public_key.is_empty():
		key = crypto.generate_rsa(2048)
		public_key = key.save_to_string(true)
		identity = public_key.sha256_text().left(16)
	signed_in = true
	address = ip
	name_tag = nickname
	prefill_address = address
	prefill_name = name_tag
	code = "%s:%d:%s:%s"%[ip,socket.get_local_port(),identity,nickname]
	refresh_in = 0
	notice = ""
	rebuild()
	save()

func sign_out():
	if not signed_in:
		return
	broadcast_to_friends("bye")
	socket.close()
	signed_in = false
	name_tag = ""
	address = ""
	code = ""
	notice = ""
	save()
	rebuild()

func _exit_tree():
	if signed_in:
		broadcast_to_friends("bye")
	socket.close()

func rebuild():
	var prior := friends.duplicate()
	friends.clear()
	incoming.clear()
	outgoing.clear()
	if signed_in:
		for id in contacts:
			var person: Dictionary = contacts[id]
			match person.state:
				"friend":
					var old: Dictionary = prior.get(id,{})
					friends[id] = {"name":person.name,"online":old.get("online",false),"seen":old.get("seen",0),"ip":person.ip}
				"sent": outgoing[id] = person.name
				"received": incoming[id] = person.name
	changed.emit()

func request_friend(value: String):
	if not signed_in:
		return
	var a := value.strip_edges().split(":",true,3)
	if a.size()!=4 or not private_ip(a[0]) or not a[1].is_valid_int() or int(a[1])<=0 or int(a[1])>65535 or (not testing and int(a[1])!=PORT) or a[2].length()!=16 or not a[2].is_valid_hex_number() or not valid_name(a[3]):
		status("Paste a complete LAN friend code.")
		return
	var id := a[2]
	if id==identity or (a[0]==address and int(a[1])==socket.get_local_port()):
		status("That is your own code.")
		return
	if contacts.has(id) and contacts[id].state!="sent":
		status("Already friends or awaiting your response.")
		return
	if contacts.size()>=LIMIT and not contacts.has(id):
		status("Remove a contact before adding another.")
		return
	contacts[id] = {"name":a[3],"ip":a[0],"port":int(a[1]),"state":"sent"}
	send_to(id,"ask")
	update_list("Request sent. Both players must open the game on the same LAN.")

func respond(id: String,accept: bool):
	if not incoming.has(id):
		return
	if not accept:
		remove_friend(id)
		return
	contacts[id].state = "friend"
	send_to(id,"yes")
	update_list("Friend added.")
	send_to(id,"ping")

func remove_friend(id: String):
	if not signed_in or not contacts.has(id):
		return
	send_to(id,"remove")
	contacts.erase(id)
	update_list("")

func update_list(message: String):
	notice = message
	save()
	rebuild()

func broadcast_to_friends(op: String):
	for id in friends:
		send_to(id,op)

func send_to(id: String,op: String):
	var to: Dictionary = contacts[id]
	var msg := JSON.stringify([op,id,name_tag,address,int(Time.get_unix_time_from_system()),crypto.generate_random_bytes(8).hex_encode()])
	var sig := crypto.sign(HashingContext.HASH_SHA256,msg.sha256_buffer(),key)
	var packet := JSON.stringify([msg,public_key,Marshalls.raw_to_base64(sig)]).to_utf8_buffer()
	if socket.set_dest_address(to.ip,to.port)==OK:
		socket.put_packet(packet)

func receive(raw: PackedByteArray,ip: String,source_port: int):
	if raw.size()>1450 or not private_ip(ip) or (not testing and source_port!=PORT):
		return
	var envelope = JSON.parse_string(raw.get_string_from_utf8())
	if not envelope is Array or envelope.size()!=3 or not envelope[0] is String or not envelope[1] is String or not envelope[2] is String:
		return
	var msg: String = envelope[0]
	var data = JSON.parse_string(msg)
	if not data is Array or data.size()!=6 or data[1]!=identity or data[3]!=ip or not data[0] is String or not data[2] is String or not valid_name(data[2]) or not data[4] is float:
		return
	if absf(Time.get_unix_time_from_system()-data[4])>120 or replay.has(msg):
		return
	var id: String = envelope[1].sha256_text().left(16)
	var op: String = data[0]
	if id==identity or (not contacts.has(id) and op!="ask" and op!="ping"):
		return
	var pub := CryptoKey.new()
	if pub.load_from_string(envelope[1],true)!=OK or not crypto.verify(HashingContext.HASH_SHA256,msg.sha256_buffer(),Marshalls.base64_to_raw(envelope[2]),pub):
		return
	replay[msg] = Time.get_ticks_msec()
	if not contacts.has(id):
		if contacts.size()>=LIMIT:
			return
		contacts[id] = {"name":data[2],"ip":ip,"port":source_port,"state":"received"}
		if op=="ping":
			send_to(id,"remove")
			contacts.erase(id)
			return
		update_list("Friend request from "+data[2])
		return
	var c: Dictionary = contacts[id]
	if c.ip!=ip or c.port!=source_port or c.name!=data[2]:
		c.ip = ip
		c.port = source_port
		c.name = data[2]
		update_list("")
	if op=="remove":
		contacts.erase(id)
		update_list("")
		return
	if op=="ask" and c.state=="friend":
		send_to(id,"yes")
	if c.state=="sent" and op in ["yes","ask","ping"]:
		c.state = "friend"
		update_list("Friend added.")
	if c.state!="friend":
		return
	if op=="ping":
		send_to(id,"pong")
	var person: Dictionary = friends[id]
	person.seen = Time.get_ticks_msec()
	if person.online!=(op!="bye"):
		person.online = op!="bye"
		changed.emit()

func _process(dt: float):
	if not signed_in:
		return
	for i in mini(socket.get_available_packet_count(),12):
		var raw := socket.get_packet()
		receive(raw,socket.get_packet_ip(),socket.get_packet_port())
	refresh_in -= dt
	if refresh_in>0:
		return
	refresh_in = 3.0
	var now := Time.get_ticks_msec()
	for token in replay.keys():
		if now-replay[token]>245000:
			replay.erase(token)
	for id in friends:
		var person: Dictionary = friends[id]
		if person.online and now-person.seen>9500:
			person.online = false
			changed.emit()
		send_to(id,"ping")
	for id in outgoing:
		send_to(id,"ask")
