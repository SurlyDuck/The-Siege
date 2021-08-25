extends Spatial

"""
	Barricade.gd
	
	Handle and store data about all kinds of entrance barricades.

"""

export(float) var bonus_health = 0

var _initialized = false
var deployed = false 
var attached = false #when is close to entrance but not deployed
var camera = null
var windows = []
var closest_window = null
var last_camera_pos = Vector3.ZERO
var last_mouse_pos = Vector2.ZERO

func init(windows,camera):
	self.windows = windows
	self.camera = camera
	self._initialized = true
	self.last_camera_pos = camera.get_global_transform().origin
	
	set_process_input(true)

#move barrier with keyboard when not attached
func _process(delta):
	if last_camera_pos != camera.get_global_transform().origin:
		move_with_mouse(last_mouse_pos)
	

#move barrier when not attached
func _input(event):
	if event is InputEventMouseMotion and _initialized:
		move_with_mouse(event.position)

func move_with_mouse(mouse_pos):
	check_window_attachment()
	if attached: return
	
	var i_pos = camera.project_ray_origin(mouse_pos)
	var f_pos = i_pos + camera.project_ray_normal(mouse_pos) * 10
		
	global_transform.origin = f_pos
		
	last_mouse_pos = mouse_pos
	last_camera_pos = camera.get_global_transform().origin
		

#if is close enough to attach to a window, it should stay there
func check_window_attachment():
	for window in windows:
		if window.is_player_hovering():
			attached = true
			global_transform = window.get_child(0).get_global_transform()
			return
		
	
	attached = false

func check_door_attachment():
	pass

#TODO: destroy barricade
func destroy():
	pass
