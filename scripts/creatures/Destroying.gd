extends Node

"""
	Destroying.gd
	
	Creature Destroying state.
"""

signal Destroying
signal exit

var busy = false
var orders = []
var k_body = null
var target = null
var destroying = false
var on_target = false
var inside_nav = null

#initialize this state
func init(k_body,nav_areas,speed,supplies,animator,inventory,
creatures_enum,creature_type,entrances):
	self.k_body = k_body
	self.orders = k_body.get_orders()
	self.inside_nav = nav_areas.get_node('InsideNavigation')
	
	get_destroying_order()
	
func update(delta):
	if k_body == null: return
	
	if destroying and not on_target:
		#move to target
		var target_pos = target.get_global_transform().origin
		if not k_body.move_to(target_pos,inside_nav,2):
			on_target = true
			k_body.destroy_furniture(target)
			k_body.remove_order()
			get_destroying_order()
	

func get_destroying_order():
	if orders == []: return false
	
	match orders[0].keys()[0]:
		Globals.ORDERS.DESTROY:
			destroying = true
			target = orders[0].values()[0]
			on_target = false
	return true

func is_state_busy():
	return busy

func exit():
	destroying = false
	orders = []
	busy = false
	on_target = false
	target = null
