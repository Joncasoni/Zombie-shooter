extends RefCounted

const Actor = preload("res://actor.gd")
const Plasma = preload("res://plasma.gd")
var burns := {}
var wells := []

func clear():
	burns.clear()
	wells.clear()

func effect(game, gun: int, at: Vector3, end := Vector3.ZERO):
	game.evolution_fx(gun,at,end)
	if game.online and game.multiplayer.get_peers().size():
		game.evolution_fx.rpc(gun,at,end)

func center(z: Actor) -> Vector3:
	return z.position+Vector3.UP

# Only level geometry blocks secondary hits. Snapshot before removing victims.
func nearby(game, at: Vector3, radius: float) -> Array[Actor]:
	var found: Array[Actor] = []
	for z: Actor in game.infected.values():
		if z.hp<=0 or at.distance_squared_to(center(z))>radius*radius:
			continue
		var query := PhysicsRayQueryParameters3D.create(at,center(z),1)
		if game.get_world_3d().direct_space_state.intersect_ray(query).is_empty():
			found.append(z)
	return found

func damage(game, p: Actor, z: Actor, power: int) -> bool:
	z.hp -= power
	if z.hp>0:
		return false
	game.resolve_kill(p,z)
	return true

func impact(game, bolt: Plasma, z: Actor, result: Dictionary):
	var p: Actor = bolt.shooter
	var at: Vector3 = result.position+result.normal*0.06
	match bolt.weapon_id:
		0:
			effect(game,0,at)
			for target in nearby(game,at,2):
				damage(game,p,target,45)
		1:
			if not z:
				return
			var used := [z]
			at = center(z)
			for power in [32,22,14]:
				var next: Actor
				for other in nearby(game,at,4):
					if other in used:
						continue
					if not next or at.distance_squared_to(center(other))<at.distance_squared_to(center(next)):
						next = other
				if not next:
					break
				used.append(next)
				effect(game,1,at,center(next))
				at = center(next)
				damage(game,p,next,power)
		2:
			if z and z.hp>0:
				# Pellets refresh one timer without postponing the next tick.
				if not burns.has(z):
					effect(game,2,at)
				burns[z] = [p,6,burns[z][2] if burns.has(z) else 0.5]
		4:
			effect(game,4,at,at+bolt.direction)
		5:
			if z and z.hp<=0:
				var blasts := [center(z)]
				while not blasts.is_empty():
					at = blasts.pop_back()
					effect(game,5,at)
					for target in nearby(game,at,3):
						if damage(game,p,target,180):
							blasts.append(center(target))
		6:
			if bolt.charged:
				effect(game,6,at)
				for target in nearby(game,at,4):
					if target.species!=Actor.Species.ORACLE:
						target.stunned = 1.2
					damage(game,p,target,95)
		7:
			if bolt.charged:
				effect(game,7,at)
				wells.append([p,at,2.0])

func advance(game, dt: float):
	for z in burns.keys():
		var burn: Array = burns[z]
		if not is_instance_valid(z) or z.hp<=0 or not is_instance_valid(burn[0]):
			burns.erase(z)
			continue
		burn[2] -= dt
		while burn[2]<=0.00001:
			burn[2] += 0.5
			burn[1] -= 1
			if damage(game,burn[0],z,22) or burn[1]<=0:
				burns.erase(z)
				break
	for i in range(wells.size()-1,-1,-1):
		var well: Array = wells[i]
		if not is_instance_valid(well[0]):
			wells.remove_at(i)
			continue
		well[2] -= dt
		for z in nearby(game,well[1],5):
			if well[2]<=0.00001:
				damage(game,well[0],z,400)
			elif z.species!=Actor.Species.ORACLE:
				var pull: Vector3 = well[1]-center(z)
				pull.y = 0
				z.move_and_collide(pull.limit_length(6.0*dt))
		if well[2]<=0.00001:
			wells.remove_at(i)
