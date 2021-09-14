extends Node

"""
	Main.gd
	
	Game manager.
	Init ui, audio, world and player Input. Also deal with some
	events from the rest of the game.
"""

signal input_initialized
signal world_initialized
signal ui_initialized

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
	_world.init()
	emit_signal("world_initialized")
	
	yield(self,"input_initialized")
	#input signals that connect to the world
	_input.connect("left_mouse_pressed",_world,"select_on_level")
	_input.connect("cancel_pressed",_world,"unselect_on_level")
	
	#input signals that connect to the world level
	var lvl = _world.get_level_obj()
	_input.connect("movement_key_pressed",lvl,'update_camera_dir')
	
	#world signals that connect to the level
	_world.connect('new_day',lvl,'update_day')
	_world.connect('time_passed',lvl,'check_spawn_time')
	_world.connect('time_passed',lvl,'check_dawn_time')
	_world.connect('time_speed_changed',lvl,'set_game_speed')
	
	yield(self,"ui_initialized")
	#ui signals that connect to the world level
	_ui.connect("new_border_state",lvl,'update_camera_dir_fixed')
	_ui.connect("level_item_selected",lvl,'give_current_player_item')
	_ui.connect("destroy_furniture_pressed",lvl,'give_order')
	_ui.connect("travel_order_pressed",lvl,'give_order')
	_ui.connect("build_button_pressed",lvl,'add_barricade')
	
	#ui signals that connect to the world
	_ui.connect("speed_button_pressed",_world,'set_time_speed')
	
func init_input():
	_input.init(_ui,_world.get_level_obj().get_camera())
	
	#input signals that connect to main
	_input.connect("area_entered",self,"select_area_entered")
	_input.connect("area_exited",self,"select_area_exited")
	
	emit_signal("input_initialized")
	
func init_ui():
	var lvl = _world.get_level_obj()
	
	#level data
	var level_items = lvl.get_items()
	var player_inventory = lvl.get_current_player_inventory()
	var siege_material = lvl.get_siege_material()
	var world_scene = lvl.get_world()
	
	_ui.init(level_items,player_inventory,siege_material,world_scene)
	emit_signal("ui_initialized")
	
	#level signals that connect to the UI
	lvl.connect('player_selected',_ui,'show_player_needs_panel')
	lvl.connect('door_selected',_ui,'show_entrance_info')
	lvl.connect('window_selected',_ui,'show_entrance_info')
	lvl.connect('furniture_selected',_ui,'show_furniture_info')
	lvl.connect('updated_items',_ui,'update_items')
	lvl.connect('current_player_inventory_updated',_ui,'update_current_player_inventory')
	
	#input signals that connect to the UI
	_input.connect("cancel_pressed",_ui,"hide_all_panels")
	
	#world signals that connect to the UI
	_world.connect('time_passed',_ui,'update_time')
	
#when the player is hovering an area
func select_area_entered(area):
	area.emit_signal('mouse_entered')

#when the player stopped hovering an area
func select_area_exited(area):
	area.emit_signal('mouse_exited')






