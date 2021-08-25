extends Spatial

"""
	Entrance.gd
	
	Parent class of all entrances. Doors, windows etc.
"""

var external = true
var health = 100 setget set_health, get_health
var p_hovering = false setget , is_player_hovering
var broken = false setget , is_broken
var besieged = false setget set_besieged, is_besieged
var barricades = []

func is_external():
	return external

func get_health():
	return health

func set_health(value):
	health = value
	
	check_broken()

func is_player_hovering():
	return p_hovering

func check_broken():
	if health <= 0:
		broken = true
		hide()

func is_broken():
	return broken

func set_besieged(value):
	besieged = value

func is_besieged():
	return besieged

func add_barricade(barricade):
	barricades.append(barricade)
	health += barricade.get_bonus_health()
	
