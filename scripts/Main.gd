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
	init_ui()

func init_world():
	#TODO: connect signals
	_world.init()

func init_input():
	if _world.get_level_obj() == null:
		yield(_world,"level_loaded") #wait for level to load
	
	_input.init(_ui,_world.get_level_obj().get_camera())
	
	#connect input signals
	_input.connect("area_entered",self,"select_area_entered")
	_input.connect("area_exited",self,"select_area_exited")
	
	_input.connect("left_mouse_pressed",_world,"select_on_level")
	_input.connect("cancel_pressed",_world,"unselect_on_level")
	#print(_world.get_level_obj().name)
	
	
	

func init_ui():
	_ui.init()
	
	#level signals that connect to the UI
	var lvl = _world.get_level_obj()
	lvl.connect('player_selected',_ui,'show_player_needs_panel')
	
	#input signals that connect to the UI
	_input.connect("cancel_pressed",_ui,"hide_all_panels")
	
#when the player is hovering an area
func select_area_entered(area):
	area.emit_signal('mouse_entered')

#when the player stopped hovering an area
func select_area_exited(area):
	area.emit_signal('mouse_exited')






