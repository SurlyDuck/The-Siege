extends Spatial

"""
	LevelManager.gd
	
	Main script for all the levels.
	Spawn enemies, and deal with level logic.
"""

signal player_selected

onready var camera = $Camera
onready var players = $Players
onready var areas = $Areas
onready var supplies = $Supplies

const camera_speed = 10

var cam_dir = Vector3.ZERO

func init():
	init_players()
	init_supplies()
	randomize()
	#TODO: init camera
	pass

#to move the camera
func _physics_process(delta):
	camera.translate(cam_dir * camera_speed * delta)
	camera.transform = camera.transform.orthonormalized()
	
	cam_dir = Vector3.ZERO
	
func init_players():
	for player in players.get_children():
		player.init(areas,supplies)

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
			
			emit_signal("player_selected",player)

func select_object():
	#TODO
	pass

func update_camera_dir(keys):
	var horizontal = keys.count('Left') * -1 + keys.count('Right')
	var vertical = keys.count('Down') * -1 + keys.count('Up')
	
	cam_dir.x = horizontal
	cam_dir.y = vertical
	
func unselect_creatures():
	for player in players.get_children():
		player.selected = false

func unselect_objects():
	#TODO
	pass

func add_supply(supply,area):
	pass

func remove_supply(supply):
	pass
