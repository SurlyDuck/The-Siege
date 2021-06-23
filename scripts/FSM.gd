extends Node

"""
	FSM.gd
	
	Handles all the creature's finite state machine.
"""

signal initialized
signal stopped
signal state_changed

var states = []
var _current_state = null
var k_body = null
var nav_areas = null

func init(k_body,nav_areas):
	states = get_children()
	self.k_body = k_body
	self.nav_areas = nav_areas
	
	set_new_state(get_child(0).name)
	
	set_physics_process(true)
	emit_signal("initialized")
	
func _physics_process(delta):
	if _current_state == null: return
	
	_current_state.update(delta)

func set_new_state(state):
	_current_state = get_node(state)
	_current_state.init(k_body,nav_areas)
	
	emit_signal("state_changed")

func get_current_state():
	return _current_state

func stop_fsm():
	emit_signal("stopped")
	pass












