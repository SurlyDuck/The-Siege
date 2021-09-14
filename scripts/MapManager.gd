extends Control

"""
	MapManager.gd
	
	Manages the world map screen
"""

signal travel

export(String, FILE) var data_path = ''

var data = {}
var current_building_name = ""

onready var label_name = $Label
onready var info_panel = $Info

#debug
#func _ready():
#	init()

func init():
	load_data()
	
	label_name.text = data['name']
	
func load_data():
	var file = File.new()
	file.open(data_path,File.READ)
	
	data = file.get_as_text()
	
	file.close()
	
	data = JSON.parse(data).get_result()

func _show_info(b_name):
	info_panel.show()
	
	var label = $Info/Panel/InfoLabel
	
	var building = data['buildings'][b_name]['name']
	var pop = data['buildings'][b_name]['population']
	var dis = data['buildings'][b_name]['distance']
	var size = data['buildings'][b_name]['size']
	
	label.text = building + '\n\nDISTANCE: ' + dis + '\n\nPOPULATION: ' + pop + '\n\nSIZE: ' + size
	
	current_building_name = b_name
	
func _hide_info():
	info_panel.hide()
	pass

func travel():
	emit_signal("travel",data['buildings'][current_building_name])
	
