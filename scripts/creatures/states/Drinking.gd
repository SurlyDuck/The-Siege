extends Node

"""
	Drinking.gd
	
	Creature Drinking state.
"""

signal Drinking
signal exit
signal started_drinking

onready var drinking_timer = $Timer

var busy = false
var water_supply = null
var target = Vector3.ZERO
var inside_nav = null
var path = []
var k_body = null
var speed
var has_drink = false
var has_drink_inventory = false
var supplies
var inventory
var animator

#initialize this state
func init(k_body,nav_areas,speed,supplies,animator,inventory):
	self.inside_nav = nav_areas.get_node('InsideNavigation')
	self.k_body = k_body
	self.speed = speed
	self.supplies = supplies
	self.inventory = inventory
	self.animator = animator
	
	connect("started_drinking",self,"start_drinking")
	
	water_supply = get_inventory_drink()
	
	if water_supply == null:
		get_closest_drink()
	
func update(delta):
	if water_supply == null or has_drink:
		return
	
	var i_pos = k_body.get_global_transform().origin
	var n_pos = water_supply.get_global_transform().origin
	
	if i_pos.distance_to(n_pos) <= 0.5:
		grab_drink()
		return
	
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
	

func grab_drink():
	if not has_drink_inventory:
		supplies.remove_child(water_supply)
		inventory.add_child(water_supply)
	
	has_drink = true
	water_supply.grab()
	emit_signal("started_drinking")

func start_drinking(timer=false):
	if animator.get_current_animation() != 'Drinking' and not timer:
		animator.play_animation('Drinking')
		busy = true
		drinking_timer.connect('timeout',self,'start_drinking',[true])
		
		return
		
	if not is_instance_valid(water_supply):
		busy = false
	if k_body.get_thirsty_level() >= 99:
		busy = false
		return
	
	if is_instance_valid(water_supply):
		k_body.decrease_thirsty(water_supply.use(10))
	

#get the closest water supply to drink
func get_closest_drink():
	var k_body_pos = k_body.get_global_transform().origin
	
	var previous_closest = null
	for supply in supplies.get_children():
		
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

func get_inventory_drink():
	for item in inventory.get_children():
		if item.supply_type == item.type.WATER:
			has_drink_inventory = true
			return item
	
	return null

func is_state_busy():
	return busy

func exit():
	has_drink = false
	water_supply = null
	target = Vector3.ZERO
	path = []
	busy = false
	has_drink_inventory = false
	
	disconnect("started_drinking",self,"start_drinking")
	drinking_timer.disconnect('timeout',self,'start_drinking')
