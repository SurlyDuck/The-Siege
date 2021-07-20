extends Node

"""
	Drinking.gd
	
	Creature Drinking state.
"""

signal Drinking
signal exit

var water_supply = null
var target = Vector3.ZERO
var inside_nav = null
var path = []
var k_body = null
var speed

#initialize this state
func init(k_body,nav_areas,speed,supplies,animator):
	
	var k_body_pos = k_body.get_global_transform().origin
	
	self.inside_nav = nav_areas.get_node('InsideNavigation')
	self.k_body = k_body
	self.speed = speed
	
	#get the closest water supply to drink
	var previous_closest = null
	for supply in supplies:
		
		if supply.get_type() == supply.type.WATER:
			if previous_closest == null:
				water_supply = supply
				previous_closest = water_supply
				continue
			
			var dis_prev = k_body_pos.distance_to(previous_closest.get_global_transform().origin)
			var dis_cur = k_body_pos.distance_to(supply.get_global_transform().origin)
			
			if dis_cur< dis_prev:
				previous_closest = supply
	water_supply = previous_closest
	
func update(delta):
	if water_supply == null:
		return
	
	var i_pos = k_body.get_global_transform().origin
	var n_pos = water_supply.get_global_transform().origin
	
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
	

func exit():
	water_supply = null
	target = Vector3.ZERO
	path = []
