extends Spatial

"""
	World.gd
	
	Load, init and change levels and handle signals from main to level.
	Also deals with 'low-level' features of the game like in-game time,
	and 3D environment.
"""

signal level_loading
signal level_loaded
signal time_started
signal time_passed
signal time_speed_changed
signal new_day

enum TIME_SPEED{
	NORMAL = 0,
	FAST = 1,
	FASTEST = 2,
	SLOW = 3
}

var time_multipliers = {
	TIME_SPEED.NORMAL: 1,
	TIME_SPEED.FAST: 0.5,
	TIME_SPEED.FASTEST: 0.05,
	TIME_SPEED.SLOW: 2
}

var levels = {
	0:preload("res://scenes/levels/Level0.tscn")
	
}

onready var timer = $Timer

var current_level = 0 setget set_current_level, get_current_level
var current_time_speed = TIME_SPEED.NORMAL setget set_time_speed, get_time_speed
var current_time = 720#in minutes
var _level_obj = null

#initialize
func init(level=0):
	set_current_level(level)
	init_world_time()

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
	_level_obj.init(time_multipliers[current_time_speed])
	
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

func init_world_time():
	timer.set_wait_time(time_multipliers[current_time_speed])
	timer.start()
	
	emit_signal("time_started",current_time)

func stop_world_time():
	timer.stop()

func _update_world_time():
	current_time += 1
	
	if current_time == 1440: 
		emit_signal("new_day")
		current_time = 0
	emit_signal("time_passed",current_time)

func set_time_speed(value):
	current_time_speed = value
	
	if current_time_speed is int:
		match current_time_speed:
			0: current_time_speed = TIME_SPEED.NORMAL
			1: current_time_speed = TIME_SPEED.FAST
			2: current_time_speed = TIME_SPEED.FASTEST
			3: current_time_speed = TIME_SPEED.SLOW
	
	timer.set_wait_time(time_multipliers[current_time_speed])
	timer.start(time_multipliers[current_time_speed])
	
	emit_signal("time_speed_changed",time_multipliers[current_time_speed])

func get_time_speed():
	return current_time_speed




