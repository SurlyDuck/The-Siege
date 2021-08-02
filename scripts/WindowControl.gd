extends Spatial

"""
	WindowControl.gd
	
	Parent of all windows. 
	Close and open windows and store information about it.
"""

export(int) var health = 100
export(bool) var external = true

onready var window_area = $WindowArea
onready var window_obj = get_child(1)

var p_hovering = false setget , is_player_hovering

func init():
	window_area.connect("mouse_entered",self,'_on_mouse_entered')
	window_area.connect("mouse_exited",self,'_on_mouse_exited')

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

func is_player_hovering():
	return p_hovering

func get_health():
	return health

func is_external():
	return external
