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
var speed = 0
var supplies = null

func init(k_body,nav_areas,speed,supplies):
	states = get_children()
	self.k_body = k_body
	self.nav_areas = nav_areas
	self.speed = speed
	self.supplies = supplies
	
	set_new_state(get_child(0).name)
	
	set_physics_process(true)
	emit_signal("initialized")
	
func _physics_process(delta):
	if _current_state == null: return
	
	_current_state.update(delta)

func set_new_state(state):
	_current_state = get_node(state)
	_current_state.init(k_body,nav_areas,speed,supplies)
	
	emit_signal("state_changed")

func get_current_state():
	return _current_state

func stop_fsm():
	emit_signal("stopped")
	pass












