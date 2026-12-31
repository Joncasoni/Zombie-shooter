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
var knife_cooldown := 0.0
var easy_checked := false
var rush_left := 0.0
var rush_cooldown := 0.0
var leader_stage := 0

func _init(level: int):
	skill = level

func sees(p: Actor, other: Actor) -> bool:
	var ray := PhysicsRayQueryParameters3D.create(p.position+Vector3.UP*p.eye,other.position+Vector3.UP*other.eye*0.8,1)
	return p.get_world_3d().direct_space_state.intersect_ray(ray).is_empty()

func decide(game,p: Actor):
	leader_stage = 0
	if skill==2:
		for rival: Actor in game.players.values():
			leader_stage = maxi(leader_stage,rival.weapon)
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
			if p.weapon!=Actor.SWORD and knife_cooldown<=0 and distance<3.25 and other.weapon==leader_stage and other.weapon>p.weapon and other.hp<=game.ARENA_KNIFE_DAMAGE:
				priority -= 6
		if other==target:
			priority -= 4
		if priority<score:
			score = priority
			choice = other
	if target!=choice:
		reaction = REACTION[skill]
		easy_checked = false
		rush_left = 0.0
	target = choice
	error = Vector2(randf_range(-1,1),randf_range(-1,1))*ERROR[skill]
	if target:
		goal = target.position
	elif p.position.distance_to(goal)<2 or p.path.is_empty():
		goal = game.ARENA_STARTS.pick_random() if randf()<0.45 else Vector3.ZERO
	p.path = NavigationServer3D.map_get_path(p.get_world_3d().navigation_map,p.position,goal,true)

# Decide once per close encounter on Easy. A failed roll must not retry every frame.
func try_knife(game,p: Actor) -> bool:
	var delta := target.position-p.position
	var distance := delta.length()
	if distance>2.4:
		easy_checked = false
	if reaction>0 or knife_cooldown>0 or absf(delta.y)>1.05 or distance>3.25:
		return false
	var direction := delta.slide(Vector3.UP).normalized()
	if -p.basis.z.dot(direction)<0.78:
		return false
	var in_reach: bool = distance<=game.KNIFE_REACH
	if skill==0:
		if not in_reach or easy_checked:
			return false
		easy_checked = true
		if randf()>=0.2:
			return false
	else:
		var finishing: bool = target.hp<=game.ARENA_KNIFE_DAMAGE
		var reloading: bool = p.reload_time>0.35 or (p.magazines[0]==0 and p.reload_time<=0)
		var leader := skill==2 and target.weapon==leader_stage and target.weapon>p.weapon
		var behind := target.basis.z.dot(-direction)>0.5
		var ambush := skill==2 and behind and (leader or target.hp<=50)
		# A ready gun can earn a stage. Save knife finishes for valuable setbacks.
		var gun_ready: bool = p.cooldown<=0 and p.reload_time<=0 and p.magazines[0]>0
		if gun_ready and not leader and (target.weapon==0 or p.weapon>=Actor.SNIPER or game.ARENA_POWER[p.weapon]>=target.hp):
			return false
		if not (reloading or finishing or ambush):
			return false
		if not in_reach:
			if skill!=2 or not (ambush or (finishing and (leader or reloading or behind))):
				return false
			# Break off if the opponent pulls away or gets behind cover.
			if rush_left<=0:
				if rush_cooldown>0:
					return false
				rush_left = 0.45
				rush_cooldown = 3.0
			p.move = Vector2.UP
			p.buttons = game.SPRINT
			return true
	p.buttons = Actor.KNIFE
	p.move = Vector2.ZERO
	rush_left = 0.0
	# Allow even the slowest reload to complete before another interruption.
	knife_cooldown = 4.5
	return true

func drive(game,p: Actor,dt: float):
	p.buttons = 0
	p.move = Vector2.ZERO
	knife_cooldown -= dt
	rush_left -= dt
	rush_cooldown -= dt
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
	if p.blade_time>0:
		p.move = Vector2.ZERO
		p.buttons = 0
		return
	if visible:
		if try_knife(game,p):
			return
		if change_side<=0:
			change_side = randf_range(0.55,1.35)
			strafe = [-1.0,1.0].pick_random()*[0,0.45,0.85][skill]
		var range_goal := 4.0 if p.weapon in [2,5] else 9.0
		if aim.length()<range_goal:
			p.move = Vector2(strafe,0.4 if skill==2 and aim.length()<4 else 0.0)
		if reaction<=0 and absf(angle_difference(p.rotation.y,yaw))<0.12:
			p.buttons |= game.FIRE
