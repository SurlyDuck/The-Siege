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
	#TODO: level signals
	emit_signal("level_loading")
	
	_level_obj = levels[new_level].instance()
	add_child(_level_obj)
	_level_obj.init()
	
	emit_signal("level_loaded")

func _unload_level():
	pass

#try to select something in the level
func select_on_level():
	if _level_obj != null:
		unselect_on_level()
		
		_level_obj.select_creature()
		_level_obj.select_object()
		_level_obj.select_door()
		_level_obj.select_window()

#unselect everything from the level
func unselect_on_level():
	if _level_obj != null:
		_level_obj.unselect_creatures()
		_level_obj.unselect_objects()











