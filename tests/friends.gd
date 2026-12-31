extends SceneTree

const Social = preload("res://social.gd")
const LOOPBACK := "127.0.0.1"
var a: Social
var b: Social
var failures := 0
var paths: Array[String] = []

func _initialize():
	run.call_deferred()

func check(ok: bool, label: String):
	if not ok:
		failures += 1
		printerr("FAIL ",label)

func wait_for(condition: Callable,label: String) -> bool:
	var deadline := Time.get_ticks_msec()+4500
	while not condition.call() and Time.get_ticks_msec()<deadline:
		await process_frame
	var ok: bool = condition.call()
	check(ok,label)
	return ok

func run():
	var prefix := "user://friends-test-%d-%d-"%[OS.get_process_id(),Time.get_ticks_usec()]
	paths.assign([prefix+"a.cfg",prefix+"b.cfg"])
	await exercise()
	for peer in [a,b]:
		if is_instance_valid(peer):
			peer.free()
	await process_frame
	for path in paths:
		if FileAccess.file_exists(path):
			DirAccess.remove_absolute(ProjectSettings.globalize_path(path))
	print("Friend failures: ",failures)
	quit(1 if failures else 0)

# Pick two distinct unused local ports without claiming the real social port.
func local_ports() -> Array[int]:
	var ports: Array[int] = []
	var first := PacketPeerUDP.new()
	var second := PacketPeerUDP.new()
	if first.bind(0,LOOPBACK)==OK and second.bind(0,LOOPBACK)==OK:
		ports.assign([first.get_local_port(),second.get_local_port()])
	first.close()
	second.close()
	return ports

func exercise():
	var ports := local_ports()
	check(ports.size()==2,"loopback ports available")
	if ports.size()!=2:
		return
	a = Social.new(paths[0],ports[0],true)
	b = Social.new(paths[1],ports[1],true)
	root.add_child(a)
	root.add_child(b)
	check(not a.signed_in and not b.signed_in,"fresh profiles start signed out")
	a.sign_in("",LOOPBACK)
	check(not a.signed_in,"empty display name refused")
	a.sign_in("Nova",LOOPBACK)
	b.sign_in("Orbit",LOOPBACK)
	check(a.signed_in and b.signed_in,"two local profiles sign in")
	check(a.code!=b.code and not a.code.is_empty() and not b.code.is_empty(),"distinct friend codes")
	var original_code := a.code
	a.request_friend(a.code)
	a.request_friend("bad code")
	check(a.outgoing.is_empty(),"no request to self or an invalid code")

	a.request_friend(b.code)
	if not await wait_for(func(): return b.incoming.size()==1 and a.outgoing.size()==1,"request reaches recipient"):
		return
	var nova: String = b.incoming.keys()[0]
	var orbit: String = a.outgoing.keys()[0]
	check(b.incoming[nova]=="Nova" and a.outgoing[orbit]=="Orbit","request shows both display names")
	check(a.friends.is_empty() and b.friends.is_empty(),"pending request is not friendship")
	b.respond(nova,false)
	if not await wait_for(func(): return b.incoming.is_empty() and a.outgoing.is_empty(),"decline clears request"):
		return
	check(a.friends.is_empty() and b.friends.is_empty(),"declined request grants no friendship")

	a.request_friend(b.code)
	if not await wait_for(func(): return b.incoming.has(nova),"second request"):
		return
	a.remove_friend(orbit)
	if not await wait_for(func(): return b.incoming.is_empty() and a.outgoing.is_empty(),"sender cancels request"):
		return
	a.request_friend(b.code)
	if not await wait_for(func(): return b.incoming.has(nova),"request after cancellation"):
		return
	b.respond(nova,true)
	if not await wait_for(func(): return a.friends.has(orbit) and b.friends.has(nova),"accepted on both devices"):
		return
	check(a.friends[orbit].name=="Orbit" and b.friends[nova].name=="Nova","friend display names")
	check(b.incoming.is_empty() and a.outgoing.is_empty(),"accept clears pending requests")

	# Recreate the first profile as if the game was restarted, keeping the same storage and port.
	a.free()
	await process_frame
	a = Social.new(paths[0],ports[0],true)
	root.add_child(a)
	check(a.signed_in and a.name_tag=="Nova" and a.address==LOOPBACK,"profile restored on launch")
	check(a.code==original_code and a.friends.has(orbit),"identity and accepted friends persist")
	if not await wait_for(func(): return a.friends.has(orbit) and a.friends[orbit].online and b.friends[nova].online,"online status after restart"):
		return
	a.sign_out()
	check(not a.signed_in and a.friends.is_empty(),"sign out hides friend list")
	if not await wait_for(func(): return not b.friends[nova].online,"signed-out friend goes offline"):
		return
	a.sign_in("Nova",LOOPBACK)
	check(a.friends.has(orbit) and a.code==original_code,"sign in restores identity and friends")
	b.sign_in("OrbitTwo",LOOPBACK)
	check(b.name_tag=="OrbitTwo" and b.friends.has(nova),"rename preserves friendships")
	if not await wait_for(func(): return a.friends.has(orbit) and a.friends[orbit].name=="OrbitTwo","renamed friend updates in place"):
		return
	a.remove_friend(orbit)
	if not await wait_for(func(): return a.friends.is_empty() and b.friends.is_empty(),"friend removed from both devices"):
		return
	a.sign_out()
	check(not a.signed_in,"manual sign out")
	a.free()
	await process_frame
	a = Social.new(paths[0],ports[0],true)
	root.add_child(a)
	check(not a.signed_in,"explicit sign out survives restart")
	a.sign_in("Nova",LOOPBACK)
	check(a.friends.is_empty(),"removed friend stays removed")
