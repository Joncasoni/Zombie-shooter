extends Node
# F6 practice only. The regular game never loads this wrapper.
@export_range(1,8) var start_gun := 1
@onready var game = preload("res://main.tscn").instantiate()

func _ready():
	add_child(game)
	game.begin("solo")
	game.wave = 11
	game.next_wave()
	game.countdown = 5
	game.station.set_doors(127)
	equip(start_gun-1)

func _input(event):
	if event is InputEventKey and event.pressed and not event.echo and event.keycode>=KEY_1 and event.keycode<=KEY_8:
		equip(event.keycode-KEY_1)

func equip(gun: int):
	if not game.players.has(1):
		return
	var p = game.players[1]
	p.slot = 0
	p.guns = [gun,gun]
	p.mods = [[p.Mod.DAMAGE,p.Mod.MAGAZINE,p.Mod.RELOAD],[p.Mod.DAMAGE,p.Mod.MAGAZINE,p.Mod.RELOAD]]
	p.evolved = [true,false]
	p.evo_charge = [0,0]
	p.spin = 0
	p.reload_time = 0
	p.cooldown = 0
	p.suited = true
	p.points = 18000
	p.refill_loadout()
