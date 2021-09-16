extends "res://scripts/Creature.gd"

"""
	Zombie.gd
	
	Zombie creature.
"""

signal died
signal spawned

#each state and their base score
var states_scores = {
	"Idle":0,
	"Wandering":0,
	"Breaking":0,
	"Entering":0,
	"Attacking":0,
	"Hibernating":0,
	"Dead":0
}

export(int) var zombie_id = 30
export(int) var move_speed = 5
export(float) var entrance_damage = 0.1
export(bool) var selectable = false

onready var fsm = $FSM

var _fsm_ready = false setget set_fsm_ready, is_fsm_ready
var hibernating = false setget set_hibernating, is_hibernating
var entrances = []
var players = []
var last_damaged_entrance = null

const _entrance_distance_threshold = 10

func init(navigation_areas,entrances,players):
	initialize(100,move_speed,self)
	self.navigation_areas = navigation_areas
	self.entrances = entrances.get_children()
	self.players = players
	
	#fsm
	fsm.connect('initialized',self,'set_fsm_ready',[true])
	fsm.connect('stopped',self,'set_fsm_ready',[false])
	
	#k_body,nav_areas,speed,supplies,inventory
	fsm.init(self,navigation_areas,speed,null,null,self.entrances)
	

func _physics_process(delta):
	if is_fsm_ready():
		update_states_score()
		update_state()
		if Globals.debug_mode:
			update_debug_state_label()
		
func update_states_score():
	reset_state_scores()
	if health <= 0: states_scores["Dead"] = 1000
	if hibernating: states_scores["Hibernating"] = 999
	
	states_scores['Wandering'] += 10
	
	if _is_close_to_entrance():
		states_scores['Breaking'] += 11
	
	if not is_inside() and is_damaged_entrance_broken():
		states_scores['Entering'] += 12
	
	if is_inside():
		states_scores['Attacking'] += 13

func update_debug_state_label():
	$DebugViewPort/GUI/StateLabel.text = fsm.get_current_state().name
	pass

func reset_state_scores():
	for element in states_scores:
		states_scores[element] = 0

#the next zombie's state should be the one with higher score
func update_state():
	var max_id = states_scores.values().find(states_scores.values().max())
	
	if fsm.get_current_state().name != states_scores.keys()[max_id]:
		fsm.set_new_state(states_scores.keys()[max_id])
	
func set_fsm_ready(value):
	_fsm_ready = value

func is_fsm_ready():
	return _fsm_ready

func set_hibernating(value):
	hibernating = value

func is_hibernating():
	return hibernating

#return true if is close to any entrance
func _is_close_to_entrance():
	var i_pos = self.global_transform.origin
	
	for entrance in entrances:
		if not entrance.is_external(): continue
		
		var dis = entrance.get_global_transform().origin.distance_to(i_pos)
		if dis < _entrance_distance_threshold:
			return true
	
	return false

func is_damaged_entrance_broken():
	if last_damaged_entrance == null: return false
	return last_damaged_entrance.is_broken()

func do_damage_to_entrance(entrance):
	entrance.set_health(entrance.get_health()-entrance_damage)
	
	last_damaged_entrance = entrance
	

func get_closest_point_inside(to):
	var inside_nav = navigation_areas.get_node('InsideNavigation/PathfindingNode')
	
	return inside_nav.get_closest_point(to)

#TODO: calculate the distance to this zombie and return the
#closest
func get_closest_player():
	return players.get_children()[0]

func get_current_state():
	return fsm.get_current_state().name

func attack_player(player):
	pass
