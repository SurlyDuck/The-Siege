extends Spatial

"""
	Creature.gd
	
	Base class for all game actors, playable or not.
"""

enum WEAPONS {
	MELEE,
	COLT
}

var weapons = []
var navigation_areas = null
var health = 100
var speed = 100
var id = 0
var p_hovering = false setget , is_player_hovering
var _selectable = true setget , is_selectable
var selected = false

func initialize(health,speed,weapons):
	pass

func is_selectable():
	return _selectable

func is_player_hovering():
	return p_hovering

func exit():
	pass
