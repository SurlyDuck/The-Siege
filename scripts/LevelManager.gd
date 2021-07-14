extends Spatial

"""
	LevelManager.gd
	
	Main script for all the levels.
	Spawn enemies, and deal with level logic.
"""

onready var camera = $Camera
onready var players = $Players
onready var areas = $Areas
onready var supplies = $Supplies

func init():
	init_players()
	randomize()
	#TODO: init camera
	pass

func init_players():
	for player in players.get_children():
		player.init(areas,supplies.get_children())

func init_supplies():
	for supply in supplies.get_children():
		supply.init()

func get_camera():
	return camera

#select all creatures being hovered
func select_creature():
	for player in players.get_children():
		if player.is_selectable() and player.is_player_hovering():
			player.selected = true

func select_object():
	#TODO
	pass

func unselect_creatures():
	for player in players.get_children():
		player.selected = false

func unselect_objects():
	#TODO
	pass

