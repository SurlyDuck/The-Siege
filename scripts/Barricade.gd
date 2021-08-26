extends Spatial

"""
	Barricade.gd
	
	Handle and store data about all kinds of entrance barricades.

"""

signal barricade_constructed
signal deployed

export(float) var bonus_health = 0
export(Globals.RAW_MATERIAL) var material_type = 0
export(int) var material_amount = 0

var _initialized = false
var deployed = false 
var attached = false #when is close to entrance but not deployed
var constructed = false
var camera = null
var windows = []
var entrance = null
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
	if deployed: return
	
	if last_camera_pos != camera.get_global_transform().origin:
		move_with_mouse(last_mouse_pos)
	

#move barrier when not attached
func _input(event):
	if deployed: return
	
	if event is InputEventMouseMotion and _initialized:
		move_with_mouse(event.position)
	elif event is InputEventMouseButton and not deployed and attached:
		if event.is_action_pressed("select"):
			deployed = true
			emit_signal("deployed")
			#entrance.add_barricade(self)
	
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
			entrance = window
			return
		
	
	attached = false

func get_material_type():
	return material_type

func get_material_amount():
	return material_amount

func build(raw_material):
	var price = material_amount
	
	for mat in raw_material:
		price -= mat.use(price)
		
		if price <= 0: break
	
	constructed = true
	entrance.set_health(entrance.get_health() + get_bonus_health())
	emit_signal("barricade_constructed")

func is_constructed():
	return constructed

func get_bonus_health():
	return bonus_health

func deploy():
	emit_signal("deployed")
	pass

func check_door_attachment():
	pass

#TODO: destroy barricade
func destroy():
	pass
