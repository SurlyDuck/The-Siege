extends "res://scripts/Entrance.gd"

"""
	WindowControl.gd
	
	Parent of all windows. 
	Close and open windows and store information about it.
"""

export(int) var window_health = 100
export(bool) var external_window = true

onready var window_area = $WindowArea
onready var window_obj = get_child(1)

func init():
	health = window_health
	external = external_window
	
	window_area.connect("mouse_entered",self,'_on_mouse_entered')
	window_area.connect("mouse_exited",self,'_on_mouse_exited')
	
	#search for custom collisions
	for child in get_children():
		if child is CollisionShape:
			$WindowArea/CollisionShape.queue_free()
			remove_child(child)
			$WindowArea.add_child(child)
			break

func _on_mouse_entered():
	var material = window_obj.get_surface_material(0)
	
	material.get_next_pass().set_shader_param("thickness",-0.1)
	material.get_next_pass().set_shader_param("outline_color",Color(0.77,1.00,0.03,1.00))
	
	p_hovering = true

func _on_mouse_exited():
	var material = window_obj.get_surface_material(0)
	
	material.get_next_pass().set_shader_param("thickness",0.0)
	material.get_next_pass().set_shader_param("outline_color",Color(0.77,1.00,0.03,0.0))
	
	p_hovering = false

