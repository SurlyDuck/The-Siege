extends Node

"""
	Breaking.gd
	
	Creature Breaking state.
"""

signal Breaking
signal exit

var busy = false
var entrances = []
var closest_entrance = null
var on_entrance = false
var k_body = null
var outside_nav = null
var animator = null

#initialize this state
func init(k_body,nav_areas,speed,supplies,animator,inventory,
creatures_enum,creature_type,entrances):
	self.entrances = entrances
	self.k_body = k_body
	self.outside_nav = nav_areas.get_node('OutsideNavigation/PathfindingNode')
	self.animator = animator
	
	closest_entrance = get_closest_entrance()
	
func update(delta):
	if closest_entrance == null: return
	
	if on_entrance:
		#k_body.do_damage_to_entrance(closest_entrance)
		return
	
	if not k_body.move_to(closest_entrance.get_global_transform().origin,outside_nav,3):
		on_entrance = true
		animator.play_animation("Breaking")
		animator.set_special_frame(0.6) #will emmit special_frame signal when current animation is on this position
		animator.connect('special_frame',k_body,'do_damage_to_entrance',[closest_entrance])
		closest_entrance.set_besieged(true)
	
#TODO: move this to the zombie or creature class
func get_closest_entrance():
	var k_pos = k_body.get_global_transform().origin
	var dis = []
	
	for entrance in entrances:
		if not entrance.is_external(): continue
		
		var en_pos = entrance.get_global_transform().origin
		dis.append([en_pos.distance_to(k_pos),entrance])
	
	dis.sort_custom(self,'_ascending_sorter')
	
	return dis[0][1]
	
func is_state_busy():
	return busy

#TODO: make this a global func and move somewhere else
func _ascending_sorter(e1,e2):
	if e1[0] < e2[0]:
		return true
	return false

func exit():
	busy = false
	closest_entrance.set_besieged(false)
	entrances = []
	closest_entrance = null
	on_entrance = false
	animator.reset_special_frame() #always reset or it will keep emmiting signals
	if animator.is_connected('special_frame',k_body,'do_damage_to_entrance'):
		animator.disconnect('special_frame',k_body,'do_damage_to_entrance')




