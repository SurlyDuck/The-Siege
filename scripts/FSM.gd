extends Node

"""
	FSM.gd
	
	Handles all the creature's finite state machine.
"""

signal initialized
signal stopped
signal state_changed

enum CREATURE {
	Player,
	Zombie
}

export(NodePath) var mesh_path
export(int) var id = 0
export(CREATURE) var creature_type = CREATURE.Player

var states = []
var _current_state = null
var k_body = null
var nav_areas = null
var speed = 0
var supplies = null
var inventory = null
var entrances = []

func init(k_body,nav_areas,speed,supplies,inventory,entrances):
	states = get_children()
	self.k_body = k_body
	self.nav_areas = nav_areas
	self.speed = speed
	self.supplies = supplies
	self.inventory = inventory
	self.entrances = entrances
	
	$MeshAnimator.init(get_node(str(mesh_path) + '/AnimationPlayer'),id,
	get_node(str(mesh_path)))
	set_new_state(get_child(1).name)
	
	set_physics_process(true)
	emit_signal("initialized")
	
func _physics_process(delta):
	if _current_state == null: return
	
	_current_state.update(delta)

func set_new_state(state):
	if _current_state != null:
		if _current_state.is_state_busy():return
		_current_state.exit()
	
	_current_state = get_node(state)
	_current_state.init(k_body,nav_areas,speed,supplies,
	$MeshAnimator,inventory,CREATURE,creature_type,entrances)
	
	emit_signal("state_changed")

func get_current_state():
	return _current_state

func stop_fsm():
	emit_signal("stopped")
	pass

#override the busy variable in all states, or with exceptions
func override_busy(excpt=[]):
	#TODO
	pass










