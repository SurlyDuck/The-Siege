extends Node

"""
	Drinking.gd
	
	Creature Drinking state.
"""

signal Drinking
signal exit
signal started_drinking

var busy = false
var water_supply = null
var inside_nav = null
var k_body = null
var has_drink = false
var has_drink_inventory = false
var animator = null

#initialize this state
func init(k_body,nav_areas,speed,supplies,animator,inventory,
creatures_enum,creature_type,entrances):
	self.inside_nav = nav_areas.get_node('InsideNavigation/PathfindingNode')
	self.k_body = k_body
	self.animator = animator
	
	connect("started_drinking",self,"start_drinking")
	
	water_supply = k_body.get_inventory_supply('WATER')
	
	if water_supply == null:
		#get_closest_drink()
		water_supply = self.k_body.get_closest_supply('WATER')
	else:
		has_drink_inventory = true
		has_drink = true
		emit_signal("started_drinking")
		
func update(delta):
	if water_supply == null or has_drink:
		return
		
	var n_pos = water_supply.get_global_transform().origin
	#TODO: use a 'global' navigation instead
	if not k_body.move_to(n_pos,inside_nav):
		#grab_drink()
		k_body.add_inventory_item(water_supply)
		has_drink = true
		water_supply.grab()
		emit_signal("started_drinking")
		return

func start_drinking():
	if animator.get_current_animation() != 'Drinking':
		animator.play_animation('Drinking')
		busy = true
		k_body.use_supply(water_supply)
		
		yield(k_body,'supply_consumed')
		
		busy = false
		
func is_state_busy():
	return busy

func exit():
	has_drink = false
	water_supply = null
	busy = false
	has_drink_inventory = false
	
	disconnect("started_drinking",self,"start_drinking")
