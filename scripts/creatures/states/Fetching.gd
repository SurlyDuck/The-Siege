extends Node

"""
	Fetching.gd
	
	Creature Fetching state.
"""

signal Fetching
signal exit

var busy = false
var k_body = null
var item = null
var inside_nav = null

#initialize this state
func init(k_body,nav_areas,speed,supplies,animator,inventory,
creatures_enum,creature_type,entrances):
	self.k_body = k_body
	self.inside_nav = nav_areas.get_node('InsideNavigation/PathfindingNode')
	self.item = k_body.get_items_to_fetch()[0]
	
	animator.play_animation('Walking')

func update(delta):
	if item == null: return
	
	var item_i = item.get_global_transform().origin
	
	if not k_body.move_to(item_i,inside_nav):
		item.grab()
		k_body.add_inventory_item(item)
		
		if k_body.get_items_to_fetch().size() > 0:
			item = k_body.get_items_to_fetch()[0]
		else:
			item = null
	
func is_state_busy():
	return busy

func exit():
	busy = false
	item = null
