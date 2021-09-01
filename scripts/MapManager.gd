extends Control

"""
	MapManager.gd
	
	Manages the world map screen
"""

export(String, FILE) var data_path = ''

var data = {}

onready var label_name = $Label

#debug
func _ready():
	init()

func init():
	load_data()
	
	label_name.text = data['name']
	
func load_data():
	var file = File.new()
	file.open(data_path,File.READ)
	
	data = file.get_as_text()
	
	file.close()
	
	data = JSON.parse(data).get_result()



