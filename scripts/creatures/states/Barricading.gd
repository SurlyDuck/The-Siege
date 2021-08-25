extends Node

"""
	Barricading.gd
	
	Creature Barricading state.
"""

signal Barricading
signal exit

var busy = false
var orders =[]
var k_body = null
var inside_nav = null

var target = null
var fetching_material = false
var moving_to_build = false
var building = false

var closest_material_source = null
var barricade = null
var barricade_type = 0
var barricade_price = 0


#initialize this state
func init(k_body,nav_areas,speed,supplies,animator,inventory,
creatures_enum,creature_type,entrances):
	self.k_body = k_body
	self.orders = k_body.get_orders()
	self.inside_nav = nav_areas.get_node('InsideNavigation')
	
	barricade = get_barricade()
	barricade_type = barricade.get_material_type()
	barricade_price = barricade.get_material_amount()
	
	if k_body.get_inventory_raw_material_count(barricade_type) >= barricade_price:
		moving_to_build = true
		target = barricade
	else:
		closest_material_source = k_body.get_closest_raw_material(barricade_type)
		fetching_material = true
	
func update(delta):
	if k_body == null: return
	
	if building:
		print('go build')
	
	if fetching_material:
		if not k_body.move_to(closest_material_source.get_global_transform().origin,inside_nav,3.5):
			k_body.take_material(closest_material_source,barricade_price)
			fetching_material = false
			moving_to_build = true
		return
	
	if moving_to_build:
		if not k_body.move_to(barricade.get_global_transform().origin,inside_nav,3.5):
			moving_to_build = false
			building = true
		
		return
	
	
func get_barricade():
	for order in orders:
		if order.keys()[0] == Globals.ORDERS.BUILD_BARRICADE:
			return  order.values()[0]

func is_state_busy():
	return busy

func exit():
	orders = []
	busy = false
	
	target = null
	fetching_material = false
	moving_to_build = false
	building = false
	
	closest_material_source = null
	barricade = null
	barricade_type = 0
	barricade_price = 0
	
	
