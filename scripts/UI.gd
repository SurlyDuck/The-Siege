extends Control

"""
	UI.gd
	
	Manage all the UI and GUI in game.
"""

signal new_border_state
signal level_item_selected
signal speed_button_pressed
signal build_button_pressed
signal destroy_furniture_pressed
signal travel_order_pressed

onready var _needs_panel = $World/Needs
onready var _entrance_panel = $World/EntranceInfo
onready var _player_level_inventory = $World/Menus/PlayerLevelInventory
onready var _furniture_panel = $World/FurnitureInfo
onready var _map_panel = $World/Map

var updt_funcs = {}
var border_state = []
var level_items = []
var current_player_inventory = []
var siege_material = []
var current_selected_furniture = null
var world_scene

func init(level_items,current_player_inventory,siege_material,world_scene):
	set_process(false)
	self.level_items = level_items
	self.current_player_inventory = current_player_inventory
	self.siege_material = siege_material
	self.world_scene = world_scene
	#Input.set_mouse_mode(Input.MOUSE_MODE_CONFINED)

#update elements of the ui in real time
func _process(delta):
	if updt_funcs.empty():
		set_process(false)
		return
		
	for f in updt_funcs.keys():
		f.call_funcv(updt_funcs[f])
	
#debug ui elements
func _physics_process(delta):
	if Globals.debug_mode:
		update_fps()
		update_wood()
	
#load a panel with all the player's needs
#TODO: do not close when selecting multiple player
func show_player_needs_panel(player,updt=true):
	if updt == true and _needs_panel.is_visible():
		hide_panel(_needs_panel,"show_player_needs_panel")
		
		return
		
	_needs_panel.show()
	
	var needs = player.get_all_needs()
	var n_txt = _needs_panel.get_node("Panel/Text")
	
	n_txt.clear()
	for need in needs:
		n_txt.add_text(str(need) + ': ' + str(needs[need]) + '\n\n')
	
	if updt:
		set_process(true)
		updt_funcs[funcref(self,'show_player_needs_panel')] = [player,false]

func show_entrance_info(entrance,updt=true):
	if _entrance_panel.is_visible() and updt == true:
		
		if updt_funcs.values().find([entrance,false]) != -1:
			hide_panel(_entrance_panel,'show_entrance_info')
			return
		else:
			#panel is open but is a different entrance
			hide_panel(_entrance_panel,'show_entrance_info')
	
	_entrance_panel.show()
	
	var type = ''
	var health = str(entrance.get_health())
	
	if entrance.is_in_group('Door'):
		type = 'Door'
	else: type = 'Window'
	
	var n_txt = _entrance_panel.get_node("Panel/Info")
	n_txt.clear()
	n_txt.add_text("Type: " + type + "\n\n" + "Health: " + health + "/100")
	
	if updt:
		set_process(true)
		updt_funcs[funcref(self,'show_entrance_info')] = [entrance,false]

func show_player_level_inventory(updt=true):
	if updt and _player_level_inventory.is_visible():
		#clear everything
		for slot in _player_level_inventory.get_child(0).get_children():
			if slot.is_connected('pressed',self,'_on_level_inventory_slot_pressed'):
				slot.disconnect('pressed',self,'_on_level_inventory_slot_pressed')
				slot.set_text('')
		hide_panel(_player_level_inventory,'show_player_level_inventory')
		return 
	
	_player_level_inventory.show()
	
	if not updt:
		for slot in _player_level_inventory.get_child(0).get_children():
			if slot.is_connected('pressed',self,'_on_level_inventory_slot_pressed'):
				slot.disconnect('pressed',self,'_on_level_inventory_slot_pressed')
				slot.set_text('')
	
	#fill all items in the level
	var i = 0
	for slot in _player_level_inventory.get_child(0).get_children():
		if i > level_items.size()-1: break
		slot.set_text(level_items[i].get_desc_name())
		
		slot.connect('pressed',self,'_on_level_inventory_slot_pressed',[level_items[i]])
		i += 1
	
	var list = _player_level_inventory.get_node("PlayerPanel/ItemsList")
	list.clear()
	for item in current_player_inventory.get_children():
		list.add_text(item.get_desc_name() + str('\n'))
		
	if updt:
		set_process(true)
		updt_funcs[funcref(self,'show_player_level_inventory')] = [false]

func show_furniture_info(furniture,updt=false):
	if  _furniture_panel.is_visible() and not updt and furniture == current_selected_furniture:
		hide_panel(_furniture_panel,'show_furniture_info')
		return
	
	if  _furniture_panel.is_visible() and !updt and furniture != current_selected_furniture:
		hide_panel(_furniture_panel,'show_furniture_info')
		show_furniture_info(furniture,false)
		return
	
	if  _furniture_panel.is_visible() and updt and furniture == current_selected_furniture:
		#update info
		_furniture_panel.get_node("Panel/TitleLabel").text = furniture.get_name()
		
		if furniture.is_raw():
			hide_panel(_furniture_panel,'show_furniture_info')
		return
		
	_furniture_panel.show()
	current_selected_furniture = furniture
	var type_str = ''
	
	match furniture.get_type():
		Globals.RAW_MATERIAL.WOOD:
			type_str = 'Wood'
	
	_furniture_panel.get_node("Panel/TitleLabel").text = furniture.get_name()
	_furniture_panel.get_node("Panel/DescLabel").text = furniture.get_desc_name()
	_furniture_panel.get_node("Panel/AmountLabel").text ='Amount: ' + str(furniture.get_amount())
	_furniture_panel.get_node("Panel/TypeLabel").text ='Type: ' + type_str
	
	set_process(true)
	updt_funcs[funcref(self,'show_furniture_info')] = [furniture,true]
	

func hide_all_panels():
	_needs_panel.hide()
	_entrance_panel.hide()
	_player_level_inventory.hide()
	_furniture_panel.hide()
	updt_funcs.clear()
	_map_panel.hide()

#hide a panel and stop updating it if updt_name != ""
func hide_panel(panel,updt_name = ""):
	panel.hide()
	var updt_func_name
	
	if updt_name != "":
		
		for f in updt_funcs.keys():
			if f.get_function() == updt_name:
				updt_funcs.erase(f)
			break

func update_fps():
	$World/Debug/FPS.text = 'FPS: ' + str(Performance.get_monitor(Performance.TIME_FPS))

func update_wood():
	var total = 0
	for mat in siege_material.get_children():
		if mat.is_raw() and mat.get_type() == Globals.RAW_MATERIAL.WOOD:
			total += mat.get_amount()
	
	$World/Debug/Wood.text = 'Wood: ' + str(total)

func update_time(new_time):
	#new_time is always in minutes
	#format is: H/M
	var hour = str(new_time/60)
	var minute = str(new_time - (new_time/60) * 60)
	
	if int(hour) < 10: hour = '0' + hour
	if int(minute) < 10: minute = '0' + minute
	
	$World/WorldInfo/TimePanel/TimeLabel.text = hour + ':' + minute

func update_items(level_items):
	self.level_items = level_items

func update_current_player_inventory(inventory):
	self.current_player_inventory = inventory

func _on_level_inventory_slot_pressed(obj):
	emit_signal("level_item_selected",obj)

func _on_speed_button_pressed(value):
	emit_signal("speed_button_pressed",value)

func _on_destroy_furniture_pressed():
	var order = {Globals.ORDERS.DESTROY:current_selected_furniture}
	
	emit_signal("destroy_furniture_pressed",order)

func _on_build_button_pressed():
	emit_signal("build_button_pressed")

func _on_travel_button_pressed():
	if _map_panel.is_visible(): 
		hide_all_panels()
		return
	
	_map_panel.show()
	
	if _map_panel.get_child_count() != 0: return
	
	var world_instance = world_scene.instance()
	_map_panel.add_child(world_instance)
	world_instance.connect('travel',self,'_on_confirm_travel_order')
	world_instance.init()

func _on_confirm_travel_order(to):
	var order = {Globals.ORDERS.TRAVEL:to}
	
	emit_signal("travel_order_pressed",order)

func _on_mouse_entered_border(extra_arg_0):
	border_state.append(extra_arg_0)
	emit_signal("new_border_state",border_state)

func _on_mouse_exited_border(extra_arg_0):
	border_state.remove(border_state.find(extra_arg_0))
	emit_signal("new_border_state",border_state)

func _on_mouse_entered_corner(extra_arg_0, extra_arg_1):
	border_state.append(extra_arg_0)
	border_state.append(extra_arg_1)
	emit_signal("new_border_state",border_state)

func _on_mouse_exited_corner(extra_arg_0, extra_arg_1):
	border_state.remove(border_state.find(extra_arg_0))
	border_state.remove(border_state.find(extra_arg_1))
	emit_signal("new_border_state",border_state)


