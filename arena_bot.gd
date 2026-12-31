extends RefCounted

const Actor = preload("res://actor.gd")
const Plasma = preload("res://plasma.gd")
const REACTION = [0.85,0.43,0.22]
const ERROR = [0.103,0.046,0.017]
const TURN = [2.0,4.0,7.0]
const THINK = [0.48,0.24,0.13]
var skill: int
var target: Actor
var reaction := 0.0
var think := 0.0
var strafe := 0.0
var change_side := 0.0
var error := Vector2.ZERO
var goal := Vector3.ZERO

func _init(level: int):
	skill = level

func sees(p: Actor, other: Actor) -> bool:
	var ray := PhysicsRayQueryParameters3D.create(p.position+Vector3.UP*p.eye,other.position+Vector3.UP*other.eye*0.8,1)
	return p.get_world_3d().direct_space_state.intersect_ray(ray).is_empty()

func decide(game,p: Actor):
	var choice: Actor
	var score := INF
	for other: Actor in game.players.values():
		if other==p or other.dead or not sees(p,other):
			continue
		var distance := p.position.distance_to(other.position)
		var priority := distance
		if skill==0:
			priority += randf_range(0,6)
		elif skill==2:
			priority += other.hp*0.06
		if other==target:
			priority -= 4
		if priority<score:
			score = priority
			choice = other
	if target!=choice:
		reaction = REACTION[skill]
	target = choice
	error = Vector2(randf_range(-1,1),randf_range(-1,1))*ERROR[skill]
	if target:
		goal = target.position
	elif p.position.distance_to(goal)<2 or p.path.is_empty():
		goal = game.ARENA_STARTS.pick_random() if randf()<0.45 else Vector3.ZERO
	p.path = NavigationServer3D.map_get_path(p.get_world_3d().navigation_map,p.position,goal,true)

func drive(game,p: Actor,dt: float):
	p.buttons = 0
	p.move = Vector2.ZERO
	think -= dt
	reaction -= dt
	change_side -= dt
	if think<=0:
		think = THINK[skill]
		decide(game,p)
	while not p.path.is_empty() and (p.path[0]-p.position).slide(Vector3.UP).length()<0.38:
		p.path.remove_at(0)
	var travel := (goal if p.path.is_empty() else p.path[0])-p.position
	var aim := travel.slide(Vector3.UP)
	var visible := target!=null and not target.dead and sees(p,target)
	if visible:
		aim = target.position+Vector3.UP*(target.eye*(0.96 if skill==2 else 0.78))-p.position-Vector3.UP*p.eye
		var flight := aim.length()/Plasma.projectile_speed(p.weapon)
		aim += target.velocity.slide(Vector3.UP)*flight*[0.0,0.45,0.92][skill]
		if p.weapon==Actor.BOW:
			aim.y += 0.5*Plasma.ARROW_GRAVITY*flight*flight*[0.25,0.7,1.0][skill]
		elif p.weapon==Actor.CANNON and skill>0:
			aim.y -= 0.65
	elif skill>0:
		p.buttons |= game.SPRINT
		if p.magazines[0]<p.max_magazine()*0.5:
			p.buttons |= game.RELOAD
	var yaw := atan2(-aim.x,-aim.z)+error.x
	var speed: float = TURN[skill]*dt
	p.rotation.y = rotate_toward(p.rotation.y,yaw,speed)
	p.pitch = move_toward(p.pitch,atan2(aim.y,aim.slide(Vector3.UP).length())+error.y,speed)
	var local := p.basis.inverse()*travel.slide(Vector3.UP).normalized()
	p.move = Vector2(local.x,local.z)
	if p.weapon==Actor.SWORD:
		if visible and aim.length()<2.85 and absf(angle_difference(p.rotation.y,yaw))<0.7:
			p.buttons = game.FIRE
			if aim.length()<1.5:
				p.move = Vector2.ZERO
		else:
			p.buttons = game.SPRINT
		return
	if visible:
		if change_side<=0:
			change_side = randf_range(0.55,1.35)
			strafe = [-1.0,1.0].pick_random()*[0,0.45,0.85][skill]
		var range_goal := 4.0 if p.weapon in [2,5] else 9.0
		if aim.length()<range_goal:
			p.move = Vector2(strafe,0.4 if skill==2 and aim.length()<4 else 0.0)
		if reaction<=0 and absf(angle_difference(p.rotation.y,yaw))<0.12:
			p.buttons |= game.FIRE
