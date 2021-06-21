extends Node

"""
	Main.gd
	
	Game manager.
	Init ui, audio, world and player Input. Also deal with some
	events from the rest of the game.
"""

onready var _world = $World
onready var _audio = $Audio
onready var _ui = $UI
onready var _input = $PlayerInput


func _ready():
	#TODO: init world audio and ui here.
	#TODO: load main menu instead.
	init_world()
	init_input()

func init_world():
	#TODO: connect signals
	_world.init()

func init_input():
	_input.init(_ui)
	
	##input level signals##
	if _world.get_level_obj() == null:
		yield(_world,"level_loaded") #wait for level to load
		
	print(_world.get_level_obj().name)








