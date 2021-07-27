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
	"Wandering":0
}

export(int) var zombie_id = 30
export(int) var move_speed = 5
export(bool) var selectable = false

onready var fsm = $FSM

var _fsm_ready = false setget set_fsm_ready, is_fsm_ready

func init(navigation_areas):
	initialize(100,move_speed,self)
	self.navigation_areas = navigation_areas
	
	#fsm
	fsm.connect('initialized',self,'set_fsm_ready',[true])
	fsm.connect('stopped',self,'set_fsm_ready',[false])
	
	#k_body,nav_areas,speed,supplies,inventory
	fsm.init(self,navigation_areas,speed,null,null)

func _physics_process(delta):
	if is_fsm_ready():
		update_states_score()
	
func update_states_score():
	pass

func set_fsm_ready(value):
	_fsm_ready = value

func is_fsm_ready():
	return _fsm_ready








