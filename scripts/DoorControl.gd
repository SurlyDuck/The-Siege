extends "res://scripts/Entrance.gd"

"""
	DoorControl.gd
	
	Parent of all doors. Open and close doors and store
	information about it.
"""

export(float) var door_health = 100
export(NodePath) var opened
export(NodePath) var closed
export(bool) var external_door = true

onready var door_area = $DoorArea

func init():
	health = door_health
	external = external_door
	
	opened = get_node(opened)
	closed = get_node(closed)
	
	door_area.connect('body_entered',self,'_on_body_entered')
	door_area.connect('body_exited',self,'_on_body_exited')
	
	door_area.connect('mouse_entered',self,'_on_mouse_entered')
	door_area.connect('mouse_exited',self,'_on_mouse_exited')

func _on_body_entered(body):
	if body.name == 'Floor': return #TODO: solve this with layers
	opened.hide()
	closed.show()
	
func _on_body_exited(body):
	if body.name == 'Floor': return #TODO: solve this with layers
	opened.show()
	closed.hide()

func _on_mouse_entered():
	var material = [opened.get_surface_material(0)]
	material.append(closed.get_surface_material(0))
	for mat in material:
		mat.get_next_pass().set_shader_param("thickness",-0.1)
		mat.get_next_pass().set_shader_param("outline_color",Color(0.77,1.00,0.03,1.00))
	
	p_hovering = true
	
func _on_mouse_exited():
	var material = [opened.get_surface_material(0)]
	material.append(closed.get_surface_material(0))
	
	for mat in material:
		mat.get_next_pass().set_shader_param("thickness",0.0)
		mat.get_next_pass().set_shader_param("outline_color",Color(0.77,1.00,0.03,0.0))
	
	p_hovering = false
	












