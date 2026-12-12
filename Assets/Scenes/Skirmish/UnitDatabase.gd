@tool
class_name UnitDatabase extends Node

@export var unit_instance_data: Dictionary[String, PackedScene]
@export var unit_data: Dictionary[String, Unit]

func get_unit_instance(id: String) -> PackedScene:
	#Renvoie la scène correspondant à l'unité associée à l'ID donnée en paramètre
	if not unit_instance_data.has(id): return null
	return unit_instance_data[id]

func get_unit(id: String) -> Unit:
	#Renvoie l'unité associée à l'ID donnée en paramètre
	if not unit_data.has(id): return null
	return unit_data[id]
