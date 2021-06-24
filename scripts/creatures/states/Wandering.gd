extends Node

"""
	Wandering.gd
	
	Creature wandering state.
"""

signal Wandering
signal exit

var k_body
var nav_areas
var speed
var target = Vector3.ZERO
var walking_area

var mvd = Vector3.ZERO

func init(k_body,nav_areas,speed):
	self.k_body = k_body
	self.nav_areas = nav_areas
	self.speed = speed
	self.walking_area = nav_areas.get_node('Navigation')
	
func update(delta):
	var i_pos = k_body.get_global_transform().origin
	
	if Input.is_action_just_pressed("select"):
		var twodscr = get_child(0)
		var cam = nav_areas.get_parent().get_node("Camera")
		var mouse_pos = twodscr.get_global_mouse_position()
		
		var from = cam.project_ray_origin(mouse_pos)
		var to = from + cam.project_ray_normal(mouse_pos) * 1000
		
		var target = walking_area.get_closest_point_to_segment(from,to)
		
		var path = walking_area.get_simple_path(i_pos,target,true)
		print(k_body.translation)
		k_body.translation = path[path.size()-1]
	
	"""
	var dir = Vector3.FORWARD
	
	k_body.move_and_slide(dir.normalized() * speed)
	
	k_body.look_at(k_body.get_global_transform().origin + dir,Vector3.UP)
	"""
	
func exit():
	target = Vector3.ZERO
	pass
