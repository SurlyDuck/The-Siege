extends Node

"""
	PlayerInput.gd
	
	Gather all the player's mouse/keyboard/joystick inputs.
"""

signal left_mouse_pressed(pos)

var twod_screen

func init(twod_screen):
	self.twod_screen = twod_screen
	
	set_process_input(true)

func _input(event):
	if event.is_action_pressed("select"):
		emit_signal("left_mouse_pressed",twod_screen.get_global_mouse_position())
