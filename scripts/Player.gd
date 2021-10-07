extends "res://scripts/Creature.gd"

"""
	Player.gd
	
	Player creature.
"""

signal searching_supplies
signal supply_consumed
signal grabbed_supplies

var outlines_material = []
var orders = []

#each state and their base score
var states_scores = {
	"Idle":0,
	"Dead":0,
	"Wandering":0,
	"Drinking":0,
	"Fetching":0,
	"Shooting":0,
	"Avoiding":0,
	"Destroying":0,
	"Barricading":0,
	"Eating":0,
	"Sleeping":0,
	"Toilet":0,
	"Travelling":0
}

var _current_outline_meshs = []

#TODO: mesh must be loaded at run-time according to ID
onready var mesh = $Chuck3
onready var fsm = $FSM
onready var needs = $Needs
onready var inventory = $Inventory
onready var consumer_timer = $ConsumerTimer
onready var building_timer = $BuildingTimer
onready var sleeping_timer = $SleepingTimer
onready var toilet_timer = $ToiletTimer
onready var travel_timer = $TravelTimer
onready var sight_ray = $SightRayCast

export(int) var player_id = 0
export(int) var move_speed = 10
export(bool) var selectable = true

var _fsm_ready = false setget set_fsm_ready, is_fsm_ready
var _needs_values =[]
var supplies = null
var zombies = null
var entrances = null
var events_generator = null
var need_threshold = 30
var items_to_fetch = []
var game_speed = 0 setget set_game_speed
var siege_material = null
var sleep_process = false setget set_sleep_process, is_in_sleep_process
var toilet_process = false setget set_toilet_process, is_in_toilet_process
var travel_process = false setget set_travel_process, is_in_travel_process
var exit_points = []

const ZOMBIE_DISTANCE_THRESHOLD = 2.0 #zombies are a bit too close to the player below this

func init(nav_areas,supplies,zombies,entrances,game_speed,siege_material,
exit_points,events_generator):
	initialize(100,move_speed,self)
	id = player_id
	_selectable = selectable
	navigation_areas = nav_areas
	self.supplies = supplies
	self.zombies = zombies
	self.entrances = entrances
	self.game_speed = game_speed
	self.siege_material = siege_material
	self.exit_points = exit_points
	self.events_generator = events_generator
	load_outline()
	hide_weapons_mesh(mesh)
	hide_objects_mesh(mesh)
	
	#fsm signals
	fsm.connect("initialized",self,"set_fsm_ready",[true])
	fsm.connect("stopped",self,"set_fsm_ready",[false])
	
	fsm.init(self,navigation_areas,speed,supplies,inventory,entrances)
	
	#init needs system
	needs.init(game_speed)
	
func _physics_process(delta):
	if is_fsm_ready():
		update_state_score()
		update_state()
		
#load outline for all playable characters
func load_outline():
	var out_path = 'res://resources/char_materials_path/' + str(player_id) + '.txt'
	
	var file = File.new()
	file.open(out_path,File.READ)
	var reading = true
	
	while reading:
		var line = file.get_line()
		if line == '': 
			reading = false
			break
		
		var mat = load(line)
		
		outlines_material.append(mat)
	
	file.close()
	hide_outline()
	

func show_outline():
	for material in outlines_material:
		material.get_next_pass().set_shader_param("thickness",0.05)
		material.get_next_pass().set_shader_param("outline_color",Color(0.77,1.00,0.03,1.00))
	p_hovering = true
	"""
	for mesh in _current_outline_meshs: mesh.show()
	p_hovering = true
	"""
	
func hide_outline():
	for material in outlines_material:
		material.get_next_pass().set_shader_param("thickness",0.0)
		material.get_next_pass().set_shader_param("outline_color",Color(0.77,1.00,0.03,0.0))
	p_hovering = false
	"""
	for mesh in _current_outline_meshs: mesh.hide()
	p_hovering = false
	"""

func update_state_score():
	reset_table_score()
	_needs_values = get_all_needs()
	if health <= 0: states_scores["Dead"] = 1000
	
	#states_scores["Idle"] += 1000.0
	states_scores["Wandering"] += 10.0
	
	if has_water() and _needs_values['Thirsty'] <= need_threshold:
		states_scores["Drinking"] += 11.5
	if has_food() and is_hungry():
		states_scores["Eating"] += 11.2
	if has_items_to_fetch():
		states_scores["Fetching"] += 11.0
	if is_already_fetching():
		states_scores["Fetching"] += 2.0
	if get_besieged_windows() != [] and has_weapon():
		states_scores["Shooting"] += 12.0
	if are_zombies_in_the_house() and has_weapon():
		states_scores["Shooting"] += 12.0
	if are_zombies_too_close() and has_weapon(): #gather distance to shoot
		states_scores["Avoiding"] += 30.0
	if has_destroy_orders():
		states_scores["Destroying"] += 10.5
	if has_barricading_orders() and has_barricading_material():
		states_scores["Barricading"] += 10.9
	if has_bed() and is_sleepy():
		states_scores["Sleeping"] += 10.9
	if is_in_sleep_process():
		states_scores["Sleeping"] += 50.0#too high 
	if has_toilet() and is_shitting():
		states_scores["Toilet"] +=  11.6
	if is_in_toilet_process():
		states_scores["Toilet"] +=  50.0
	if has_travel_orders():
		states_scores["Travelling"] += 11
	if is_already_travelling():
		states_scores["Travelling"] += 4.0
	#print(needs_values)
	#TODO: update thirsty
	
func reset_table_score():
	for element in states_scores:
		states_scores[element] = 0

#the next player's state should be the one with higher score
func update_state():
	var max_id = states_scores.values().find(states_scores.values().max())
	
	if fsm.get_current_state().name != states_scores.keys()[max_id]:
		fsm.set_new_state(states_scores.keys()[max_id])
	
	pass

func has_water():
	#in the level
	for supply in supplies.get_children():
		if supply.supply_type == supply.type.WATER:
			return true
	
	#in the inventory
	for item in inventory.get_children():
		if not item.is_in_group('Supply'):continue
		if item.supply_type == item.type.WATER:
			return true
	return false

func has_food():
	#in the level
	for supply in supplies.get_children():
		if supply.supply_type == supply.type.FOOD:
			return true
	
	#in the inventory
	for item in inventory.get_children():
		if not item.is_in_group('Supply'):continue
		if item.supply_type == item.type.FOOD:
			return true
	return false

func has_weapon():
	#TODO: in the level
	
	#in the inventory
	for item in inventory.get_children():
		if item.is_in_group('Weapon'):return true 
	
	return false

func has_bed():
	for material in siege_material.get_children():
		if material.is_in_group('Bed'): return true
	
	return false

func has_toilet():
	for material in siege_material.get_children():
		if material.is_in_group('Toilet'): return true
	
	return false

func has_items_to_fetch():
	return items_to_fetch.size() != 0

func has_destroy_orders():
	for order in orders:
		if order.keys()[0] == Globals.ORDERS.DESTROY:
			return true
	
	return false

func has_barricading_orders():
	for order in orders:
		if order.keys()[0] == Globals.ORDERS.BUILD_BARRICADE:
			return true
	
	return false

func has_travel_orders():
	for order in orders:
		if order.keys()[0] == Globals.ORDERS.TRAVEL:
			return true
	
	return false

func has_barricading_material():
	for order in orders:
		if order.keys()[0] == Globals.ORDERS.BUILD_BARRICADE:
			var mat = get_raw_material_count(order.values()[0].get_material_type())
			mat += get_inventory_raw_material_count(order.values()[0].get_material_type()) 
			
			return mat >= order.values()[0].get_material_amount()
	
	return false
	
func are_zombies_breaking():
	for zombie in zombies.get_children():
		if zombie.get_current_state() == 'Breaking':
			return true
	return false

func are_zombies_in_the_house():
	for zombie in zombies.get_children():
		if zombie.is_dead(): continue
		if zombie.is_inside():
			return true
		continue
	return false
	

func are_zombies_too_close():
	for zombie in zombies.get_children():
		if zombie.is_dead(): continue
		if get_global_position().distance_to(zombie.get_global_transform().origin) <= ZOMBIE_DISTANCE_THRESHOLD:
			return true
	
	return false
	

func is_already_fetching():
	return fsm.get_current_state().name == 'Fetching'

func is_already_travelling():
	return fsm.get_current_state().name == 'Travelling'

func is_zombie_visible(zombie,exclude_others=true):
	sight_ray.set_cast_to(get_global_position() - zombie.get_global_transform().origin)
	sight_ray.force_raycast_update()
	
	if not exclude_others:
		if sight_ray.is_colliding():
			return sight_ray.get_collider().get_parent().is_in_group('Zombie')
	
	if sight_ray.is_colliding():
		return sight_ray.get_collider().get_parent() == zombie
			
	return false

func is_hungry():
	return _needs_values['Hungry'] <= need_threshold

func is_sleepy():
	return _needs_values['Sleep'] <= need_threshold

func is_shitting():
	return _needs_values['Bowels'] <= need_threshold

func decrease_thirsty(value):
	var final_value = int(clamp(needs.get_need('Thirsty') + value,0,100))
	needs.update_need('Thirsty',final_value)

func decrease_hungry(value):
	var final_value = int(clamp(needs.get_need('Hungry') + value,0,100))
	needs.update_need('Hungry',final_value)

func decrease_sleep(value=3):
	var final_value = int(clamp(needs.get_need('Sleep') + value,0,100))
	needs.update_need('Sleep',final_value)

func decrease_bowels(value=10):
	var final_value = int(clamp(needs.get_need('Bowels') + value,0,100))
	needs.update_need('Bowels',final_value)

func get_thirsty_level():
	return needs.get_need('Thirsty')

func get_hungry_level():
	return needs.get_need('Hungry')

func get_sleep_level():
	return needs.get_need('Sleep')

func get_bowels_level():
	return needs.get_need('Bowels')

#return windows that are being attacked by zombies
func get_besieged_windows():
	var entrances_list = []
	for entrance in entrances.get_children():
		if not entrance.is_in_group('Window'): continue
		if not entrance.is_besieged(): continue
		
		entrances_list.append(entrance)
	
	return entrances_list

func get_closest_besieged_window():
	var windows = get_besieged_windows()
	if windows == []: return []
	var windows_list = []
	
	for window in windows:
		var w_pos = window.get_global_transform().origin
		windows_list.append([get_global_position().distance_to(w_pos),window])
		
	windows_list.sort_custom(Globals,"ascending_sorter")
	
	return windows_list[0][1]

func get_closest_zombie_to(to,inside_only=false):
	var zombies_list = []
	
	for zombie in zombies.get_children():
		if zombie.is_dead(): continue
		if inside_only and not zombie.is_inside(): continue
		
		var z_pos = zombie.get_global_transform().origin
		zombies_list.append([get_global_transform().origin.distance_to(z_pos),zombie])
	
	if zombies_list == []: return null
	
	zombies_list.sort_custom(Globals,"ascending_sorter")
	
	return zombies_list[0][1]

func get_orders():
	return orders

func get_travel_order():
	for order in orders:
		if order.keys()[0] == Globals.ORDERS.TRAVEL:
			return order

func get_raw_material_count(type):
	var mat_count = 0
	for material in siege_material.get_children():
		if not material.is_raw(): continue
		if not material.get_type() == type: continue
		
		mat_count += material.get_amount()
		
	
	return mat_count

#TODO: the closest part
func get_closest_raw_material(type):
	var final_material = null
	
	for material in siege_material.get_children():
		if not material.is_raw(): continue
		if not material.get_type() == type: continue
		if not material.get_amount() > 0: continue
		
		final_material = material
		break
		
	return final_material

func get_inventory_raw_material_count(type):
	var final_amount = 0
	
	for item in inventory.get_children():
		if not item.is_in_group('Raw'): continue
		if item.get_type() != type: continue
		
		final_amount += item.get_amount()
	
	return final_amount

func get_inventory_raw_material(type):
	var material = []
	
	for item in inventory.get_children():
		if not item.is_in_group('Raw'): continue
		if item.get_type() != type: continue
		
		material.append(item)
	
	return material

func get_bed(): #TODO: get closest and check if it's free
	for material in siege_material.get_children():
		if material.is_in_group('Bed'): return material

func get_toilet():
	for material in siege_material.get_children():
		if material.is_in_group('Toilet'): return material

func get_exit_points():
	return exit_points

func shoot_through_window():
	var window = get_closest_besieged_window()
	var zombie = get_closest_zombie_to(get_global_transform().origin)
	var zombie_pos = zombie.get_global_transform().origin
	
	var look_dir = zombie_pos - get_global_position()
	
	look_at(get_global_position()+look_dir.normalized(),Vector3.UP)
	
	do_random_damage(10,zombie)

func shoot_zombie(zombie):
	look_at(zombie.get_global_transform().origin,Vector3.UP)
	
	do_random_damage(10,zombie)
	

func get_inventory():
	return inventory

func get_items_to_fetch():
	return items_to_fetch

func get_global_position():
	return get_global_transform().origin

func fetch_item(item):
	if inventory.get_children().find(item) != -1:
		print('Already in the inventory')
		return
	if items_to_fetch.find(item) == -1:
		items_to_fetch.append(item)
	else: print('already fetching')

func _on_AreaSelect_mouse_entered():
	show_outline()

func _on_AreaSelect_mouse_exited():
	hide_outline()

func is_fsm_ready():
	return _fsm_ready

func set_fsm_ready(value):
	_fsm_ready = value

func get_all_needs():
	return needs.get_needs()

func get_closest_supply(s_type):
	var type = 0
	var closest = null
	if supplies.get_children() == []: return closest
	
	match s_type:
		'WATER':
			type = supplies.get_child(0).type.WATER
		'FOOD':
			type = supplies.get_child(0).type.FOOD
	
	var k_body_pos = k_body.get_global_transform().origin
	var previous_closest = null
	
	for supply in supplies.get_children():
		if supply.get_type() == type:
			if previous_closest == null:
				closest = supply
				previous_closest = closest
				continue
			
			var dis_prev = k_body_pos.distance_to(previous_closest.get_global_transform().origin)
			var dis_cur = k_body_pos.distance_to(supply.get_global_transform().origin)
			
			if dis_cur< dis_prev:
				previous_closest = supply
	closest = previous_closest
	
	return closest

#returns a supply of a given type in the player's inventory.
#returns null if there is no supply of s_type
func get_inventory_supply(s_type):
	var type = 0
	var supply_obj = preload('res://scripts/Supply.gd')
	var final_supply = null
	if inventory.get_children() == []: return final_supply
	
	match s_type:
		'WATER':
			type = supply_obj.type.WATER
		'FOOD':
			type = supply_obj.type.FOOD
	
	for item in inventory.get_children():
		if item is supply_obj:
			if item.supply_type == type:
				final_supply = item
				break
	
	return final_supply

func set_game_speed(value):
	game_speed = value
	
	#update needs speed
	needs.set_game_speed(value)
	#update consurmerTimerSpeed
	consumer_timer.set_wait_time(value)
	consumer_timer.start(value)
	#update ToiletTimerSpeed
	toilet_timer.set_wait_time(value)
	toilet_timer.start(value)
	#update SleepingTimer
	sleeping_timer.set_wait_time(value)
	sleeping_timer.start()
	
	#player movement speed
	if value < 1 and value >= 0.5:
		speed = move_speed * 1.5
	elif value < 0.5:
		speed = move_speed * 2
	else: speed = move_speed
	
func set_sleep_process(value):
	sleep_process = value
	
	if sleep_process:
		sleeping_timer.connect('timeout',self,'decrease_sleep')
	else:
		if sleeping_timer.is_connected('timeout',self,'decrease_sleep'):
			sleeping_timer.disconnect('timeout',self,'decrease_sleep')

func is_in_sleep_process():
	return sleep_process

func set_toilet_process(value):
	toilet_process = value
	
	if toilet_process:
		toilet_timer.connect('timeout',self,'decrease_bowels')
	else:
		if toilet_timer.is_connected('timeout',self,'decrease_bowels'):
			toilet_timer.disconnect('timeout',self,'decrease_bowels')
	

func set_travel_process(value,event={}):
	travel_process = value
	
	if travel_process:
		
		var ev = events_generator.get_travel_event(get_travel_order())
		travel_timer.stop()
		travel_timer.connect('timeout',self,'set_travel_process',[false,ev])
		travel_timer.set_wait_time(ev["Time"])
		travel_timer.start()
	else:
		print('falls here')

func is_in_travel_process():
	return travel_process

func is_in_toilet_process():
	return toilet_process

func add_inventory_item(item):
	item.get_parent().remove_child(item)
	inventory.add_child(item)
	
	if items_to_fetch.find(item) != -1:
		items_to_fetch.erase(item)
	
	emit_signal("grabbed_supplies")

func add_order(_order):
	for order in orders:
		if order.keys()[0] == _order.keys()[0]:
			if order.values()[0] == _order.values()[0]:
				print('identical order')
				return
	
	orders.append(_order)
	
func use_supply(supply,_timer=false):
	#TODO: check if isn't being attacked. If so, stop everything
	#and emmit the supply_consumed signal.
	if not _timer:
		consumer_timer.connect('timeout',self,'use_supply',[supply,true])
		
		return
	
	#need to change this two variables everytime a new
	#supply is added to the game
	var need_level = 0
	var need_func = null
	
	if not is_instance_valid(supply):
		emit_signal("supply_consumed")
		consumer_timer.disconnect('timeout',self,'use_supply')
		return
	
	match supply.supply_type:
		supply.type.WATER:
			need_level = get_thirsty_level()
			need_func = funcref(self,'decrease_thirsty')
		supply.type.FOOD:
			need_level = get_hungry_level()
			need_func = funcref(self,'decrease_hungry')
	
	if need_level>= 99:
		emit_signal("supply_consumed")
		consumer_timer.disconnect('timeout',self,'use_supply')
		return
	
	if is_instance_valid(supply):
		need_func.call_func(supply.use(10))
	

#add material to inventory
func take_material(material,amount):
	var raw = material.take_amount(amount)
	
	inventory.add_child(raw)
	
	return raw.get_amount()


func remove_order(id=0):
	orders.remove(id)
	pass

func destroy_furniture(furniture):
	furniture.destroy()
	pass

func build_barricade(barricade,order_id=0,_timer=false):
	if not _timer:
		building_timer.connect('timeout',self,'build_barricade',[barricade,order_id,true])
		building_timer.start()
	else:
		orders.remove(order_id)
		building_timer.stop()
		barricade.build(get_inventory_raw_material(barricade.get_material_type()))
		building_timer.disconnect('timeout',self,'build_barricade')
		
func cancel_barricade():
	if not building_timer.is_stopped():
		building_timer.stop()
		building_timer.disconnect('timeout',self,'build_barricade')
	
	pass








