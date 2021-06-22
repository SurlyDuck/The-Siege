extends Spatial

"""
	LevelManager.gd
	
	Main script for all the levels.
	Spawn enemies, and deal with level logic.
"""

onready var camera = $Camera

func init():
	#TODO: init player
	#TODO: init camera
	pass


func get_camera():
	return camera



func _on_Area_mouse_entered():
	print('entered')
	pass # Replace with function body.


func _on_Area_mouse_exited():
	print('exited')
