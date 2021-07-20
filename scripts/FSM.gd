extends Node

"""
	FSM.gd
	
	Handles all the creature's finite state machine.
"""

signal initialized
signal stopped
signal state_changed

export(NodePath) var mesh_path
export(int) var id = 0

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
	
	$MeshAnimator.init(get_node(str(mesh_path) + '/AnimationPlayer'),id)
	set_new_state(get_child(1).name)
	
	set_physics_process(true)
	emit_signal("initialized")
	
func _physics_process(delta):
	if _current_state == null: return
	
	_current_state.update(delta)

func set_new_state(state):
	if _current_state != null: _current_state.exit()
	
	_current_state = get_node(state)
	_current_state.init(k_body,nav_areas,speed,supplies,
	$MeshAnimator)
	
	emit_signal("state_changed")

func get_current_state():
	return _current_state

func stop_fsm():
	emit_signal("stopped")
	pass












