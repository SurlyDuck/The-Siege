extends Node

"""
	EventsGenerator.gd
	
	Generate and return events on the level. 
"""


func init():
	randomize()

func get_travel_event(travel_order):
	var event = {
		"Time":int(travel_order[Globals.ORDERS.TRAVEL]['distance']) * (randi() %3 +1) 
		
		
	}
	
	return event
