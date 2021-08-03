extends Spatial

"""
	Entrance.gd
	
	Parent class of all entrances. Doors, windows etc.
"""

var external = true
var health = 100 setget set_health, get_health
var p_hovering = false setget , is_player_hovering

func is_external():
	return external

func get_health():
	return health

func set_health(value):
	health = value

func is_player_hovering():
	return p_hovering
