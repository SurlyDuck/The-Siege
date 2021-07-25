extends Node

"""
	PlayerInput.gd
	
	Gather all the player's mouse/keyboard/joystick inputs.
"""

signal left_mouse_pressed
signal cancel_pressed
signal area_entered(area)
signal area_exited(area)
signal movement_key_pressed(keys)

onready var raycast = $RayCast

var twod_screen
var camera
var current_areas_hovered = []

func init(twod_screen,camera):
	self.twod_screen = twod_screen
	self.camera = camera
	
	set_process_input(true)
	set_process(true)
	

#cast a ray into the game world from the mouse.
#used for areas detection.
#also detect continuous button presses.
func _process(delta):
	var to = camera.project_ray_normal(twod_screen.get_global_mouse_position()) * 1000
	var from = camera.project_ray_origin(twod_screen.get_global_mouse_position())
	raycast.set_cast_to(to)
	raycast.translation = from
		
	if raycast.is_colliding():
		#TODO FIX BUG IN HERE: only store one area per time.
		if current_areas_hovered.find(raycast.get_collider()) == -1:
			current_areas_hovered.append(raycast.get_collider())
			emit_signal("area_entered",raycast.get_collider())
	else:
		for area in current_areas_hovered:
			emit_signal("area_exited",area)
		
		current_areas_hovered.clear()
	
	var movement_keys = []
	#continuous input
	if Input.is_action_pressed("ui_left"):
		movement_keys.append('Left')
	if Input.is_action_pressed("ui_right"):
		movement_keys.append('Right')
	if Input.is_action_pressed("ui_up"):
		movement_keys.append('Up')
	if Input.is_action_pressed("ui_down"):
		movement_keys.append('Down')
	
	if movement_keys != []:
		emit_signal("movement_key_pressed",movement_keys)
	

func _input(event):
	if event.is_action_pressed("select"):
		emit_signal("left_mouse_pressed")
		#emit_signal("left_mouse_pressed",twod_screen.get_global_mouse_position())
	elif event.is_action_pressed("ui_cancel"):
		emit_signal("cancel_pressed")
	











