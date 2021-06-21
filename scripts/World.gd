extends Spatial

"""
	World.gd
	
	Load, init and change levels.
	Also manage signals between the level manager.
"""

signal level_loading
signal level_loaded

var levels = {
	0:preload("res://scenes/levels/Level0.tscn")
	
}

var current_level = 0 setget set_current_level, get_current_level
var _level_obj = null

#initialize
func init(level=0):
	set_current_level(level)

func set_current_level(value):
	current_level = value
	
	_load_level(current_level)

func get_current_level():
	return current_level

func get_level_obj():
	return _level_obj

func _load_level(new_level):
	#TODO: background loading
	#TODO: load new environment
	emit_signal("level_loading")
	
	_level_obj = levels[new_level].instance()
	add_child(_level_obj)
	
	emit_signal("level_loaded")

func _unload_level():
	pass














