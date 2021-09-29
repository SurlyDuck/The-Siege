extends Spatial

"""
	LevelManager.gd
	
	Main script for all the levels.
	Spawn enemies, and deal with level logic.
"""

signal player_selected
signal door_selected
signal window_selected
signal furniture_selected
signal updated_items
signal current_player_inventory_updated

#spawn size for each day
export(Array,int) var spawn_size = [10]
#world map this level is included
export(PackedScene) var world = PackedScene

onready var camera = $Camera
onready var players = $Players
onready var areas = $Areas
onready var supplies = $Supplies
onready var weapons = $Weapons
onready var zombies = $Zombies
onready var siege_material = $SiegeMaterial
onready var entrances = $Entrances
onready var spawn_points = $SpawnPoints
onready var exit_points = $ExitPoints
onready var spawn_timer = $SpawnTimer
onready var events_generator = $EventsGenerator

const camera_speed = 15

var cam_dir = Vector3.ZERO
var cam_dir_fixed = Vector3.ZERO #not reseted every frame
var _on_siege = true
var _items = []
var raw_material = []
var _current_player_inventory = null
var selected_player_id = 0
var current_day = 0
var day_spawn = 0
var game_speed = 1.0 setget set_game_speed

func init(game_speed):
	self.game_speed = game_speed
	
	init_pathfinding()
	init_players()
	init_supplies()
	init_weapons()
	init_zombies()
	init_entrances()
	init_siege_material()
	init_events()
	update_items()
	update_current_player(selected_player_id)
	randomize()
	
	#TODO: init camera
	
#to move the camera
func _physics_process(delta):
	camera.translate(cam_dir * camera_speed * delta)
	camera.transform = camera.transform.orthonormalized()
	
	if cam_dir != Vector3.ZERO:
		cam_dir = Vector3.ZERO
		return
		
	#cam_dir_fixed will keep the dir state
	camera.translate(cam_dir_fixed.normalized() * camera_speed * delta)
	camera.transform = camera.transform.orthonormalized()


func init_pathfinding():
	#Pathfinding.init($Areas/InsideNavigation)
	
	for node in $Areas.get_children():
		if node is GridMap:
			node.get_child(0).init(node)
	

func init_players():
	for player in players.get_children():
		player.init(areas,supplies,zombies,entrances,game_speed,
		siege_material,exit_points,events_generator)
		
		#signals
		player.connect('grabbed_supplies',self,'update_items')
		
func init_zombies():
	for zombie in zombies.get_children():
		zombie.init(areas,entrances,players)

func init_weapons():
	for weapon in weapons.get_children():
		weapon.init()

func init_supplies():
	for supply in supplies.get_children():
		supply.init()

func init_entrances():
	for entrance in entrances.get_children():
		if entrance.is_in_group('Door'):
			entrance.init()
		elif  entrance.is_in_group('Window'):
			entrance.init()
		else:
			continue

func init_siege_material():
	for material in siege_material.get_children():
		material.init()

#init single zombie
func init_zombie(zombie):
	zombie.init(areas,entrances,players)

func init_events():
	events_generator.init()

func get_camera():
	return camera

func get_items():
	return _items

func get_current_player_inventory():
	return _current_player_inventory

func get_windows():
	var win = []
	for entrance in entrances.get_children():
		if entrance.is_in_group('Window'): win.append(entrance)
	
	return win

func get_world():
	return world

func get_siege_material():
	return siege_material

#give an order to all players
#TODO: THIS WON'T WORK WELL WITH MULTIPLE PLAYERS. INSTEAD OF GIVING TO ALL
#PLAYERS, INSTEAD KEEP SEARCHING FOR IDLE ONES AND GIVE IT TO THEM.
func give_order(order):
	for player in players.get_children():
		player.add_order(order)
		

func set_game_speed(value):
	game_speed = value
	update_player_game_speed()

func update_player_game_speed():
	for player in players.get_children():
		player.set_game_speed(game_speed)

func update_current_player_inventory():
	_current_player_inventory = players.get_child(selected_player_id).get_inventory()
	
	emit_signal("current_player_inventory_updated",_current_player_inventory)
	
func update_current_player(id):
	selected_player_id = id
	
	update_current_player_inventory()

func give_current_player_item(item):
	var player = players.get_child(selected_player_id)
	
	player.fetch_item(item)



func update_items():
	_items = supplies.get_children() + weapons.get_children()
	
	emit_signal("updated_items",_items)

func add_item(item):
	#TODO
	update_items()

#TODO: check for different types of barricades
func add_barricade():
	var barricade = preload('res://scenes/WindowBarricade.tscn').instance()
	entrances.add_child(barricade)
	
	barricade.connect('deployed',self,'give_order',[{Globals.ORDERS.BUILD_BARRICADE:barricade}])
	barricade.init(get_windows(),get_camera())

#select all creatures being hovered
func select_creature():
	for player in players.get_children():
		if player.is_selectable() and player.is_player_hovering():
			player.selected = true
			
			emit_signal("player_selected",player)

func select_object():
	#siege material
	for material in siege_material.get_children():
		if material.is_selectable() and material.is_player_hovering():
			if material.is_in_group('Furniture'):
				emit_signal("furniture_selected",material)

func select_door():
	for entrance in entrances.get_children():
		if entrance.is_in_group('Door') and entrance.is_player_hovering():
			emit_signal("door_selected",entrance)
			break

func select_window():
	for entrance in entrances.get_children():
		if entrance.is_in_group('Window') and entrance.is_player_hovering():
			emit_signal("window_selected",entrance)
			break

func update_camera_dir(keys):
	var horizontal = keys.count('Left') * -1 + keys.count('Right')
	var vertical = keys.count('Down') * -1 + keys.count('Up')
	
	cam_dir.x = horizontal
	cam_dir.y = vertical

func update_day():
	current_day += 1

func update_camera_dir_fixed(keys):
	var horizontal = keys.count('Left') * -1 + keys.count('Right')
	var vertical = keys.count('Down') * -1 + keys.count('Up')
	
	cam_dir_fixed.x = horizontal
	cam_dir_fixed.y = vertical

func unselect_creatures():
	for player in players.get_children():
		player.selected = false

func unselect_objects():
	#TODO
	pass

func add_supply(supply,area):
	pass

func remove_supply(supply):
	pass

#check if it's spawn time, if so start the spawn timer
#and start the spawning routine
func check_spawn_time(time):
	if time == Globals.night_time:
		day_spawn = spawn_size[current_day]
		spawn_timer.connect('timeout',self,'spawn_zombie')
		

#if is dawn time all zombies must go into hibernation
func check_dawn_time(time):
	if time == Globals.dawn_time:
		for zombie in zombies.get_children():
			if zombie.is_dead(): continue
			
			zombie.set_hibernating(true)

#at = spawn point (child of SpawnPoints)
#random = if true will choose a random spawn point
#check_limit = if true it won't spawn if day_spawn == 0
func spawn_zombie(at=null,random=true,check_limit=true):
	if check_limit and day_spawn == 0: 
		spawn_timer.disconnect('timeout',self,'spawn_zombie')
		return
	
	var zombie = preload('res://scenes/Zombie.tscn').instance()
	
	if check_limit:
		day_spawn -= 1
	
	if random:
		var r = randi() % spawn_points.get_children().size()
		zombies.add_child(zombie)
		zombie.global_transform.origin = spawn_points.get_children()[r].global_transform.origin 
		init_zombie(zombie)
	print(zombie.name)
	#TODO: spawn in 'at' position










