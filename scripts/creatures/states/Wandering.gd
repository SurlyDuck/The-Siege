extends Node

"""
	Wandering.gd
	
	Creature wandering state.
"""

signal Wandering
signal exit

var busy = false
var k_body
var nav_areas
var speed
var target = Vector3.ZERO
var path = []
var inside_nav
var animator

var mvd = Vector3.ZERO

func init(k_body,nav_areas,speed,supplies,animator,inventory):
	self.k_body = k_body
	self.nav_areas = nav_areas
	self.speed = speed
	self.inside_nav = nav_areas.get_node('InsideNavigation')
	
	animator.play_animation('Walking')
	
func update(delta):
	var i_pos = k_body.get_global_transform().origin
	var radius = Vector3(rand_range(-10,10),0,rand_range(-10,10))
	var n_pos = Vector3(i_pos.x*radius.x,i_pos.y,i_pos.z*radius.z)
	
	if target == Vector3.ZERO:
		target = inside_nav.get_closest_point(n_pos)
		path = inside_nav.get_simple_path(i_pos,target,true)
		
		
	var dir = path[1] - i_pos
	k_body.look_at(i_pos+dir.normalized(),Vector3.UP)
	k_body.move_and_slide(dir.normalized() * speed)
	
	if target.distance_to(i_pos) < 0.5:
		target = Vector3.ZERO
	if path[1].distance_to(i_pos) < 0.5:
		path.remove(1)
		
	
	"""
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
	

	var dir = Vector3.FORWARD
	
	k_body.move_and_slide(dir.normalized() * speed)
	
	k_body.look_at(k_body.get_global_transform().origin + dir,Vector3.UP)
	"""

func is_state_busy():
	return busy

func exit():
	target = Vector3.ZERO
	path = []
	busy = false
