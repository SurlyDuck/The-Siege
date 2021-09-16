extends Node

"""
	Eating.gd
	
	Creature Eating state.
"""

signal Eating
signal exit

var busy = false
var has_inventory_food = false
var food_supply = null
var k_body = null
var animator = null
var inside_nav = null

#initialize this state
func init(k_body,nav_areas,speed,supplies,animator,inventory,
creatures_enum,creature_type,entrances):
	self.k_body = k_body
	self.animator = animator
	self.inside_nav = nav_areas.get_node('InsideNavigation/PathfindingNode')
	self.animator.play_animation('Walking')
	
	food_supply = k_body.get_inventory_supply('FOOD')
	
	if food_supply == null:
		food_supply = k_body.get_closest_supply('FOOD')
	else:
		start_eating()

func update(delta):
	if k_body == null or has_inventory_food or food_supply == null: return
	
	if not k_body.move_to(food_supply.get_global_transform().origin,inside_nav,2):
		has_inventory_food = true
		k_body.add_inventory_item(food_supply)
		food_supply.grab()
		start_eating()
		

func start_eating():
	if animator.get_current_animation() != 'Eating':
		animator.play_animation('Eating')
	busy = true
	k_body.use_supply(food_supply)
	yield(k_body,'supply_consumed')
		
	busy = false

func is_state_busy():
	return busy

func exit():
	has_inventory_food = false
	food_supply = null
	busy = false
