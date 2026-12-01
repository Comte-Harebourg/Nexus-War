extends Node3D

@export var turn: int = 1
@export var player_faction: String
@export var turn_faction: String
@export var factions: Array[String]
@onready var units: UnitManager = %Units
@onready var ui: CanvasLayer = %UI
@onready var grid: GridManager = %Grid

func _ready() -> void:
	for faction in units.get_children():
		factions.append(faction.name)
	turn_faction=factions[turn%factions.size()-1]
	player_faction = turn_faction
	ui.update_faction_ui(turn, turn_faction)

func _on_end_turn_pressed() -> void:
	turn+=1
	for unit in units.get_child(factions.find(turn_faction)).get_children():
		print(factions[factions.find(turn_faction)])
		unit.moral = unit.maxMoral
		unit.demoralized_member = 0
	turn_faction=factions[turn%factions.size()-1]
	player_faction = turn_faction
	ui.update_faction_ui(turn, turn_faction)
	ui.hide_action_ui()
	grid.unselect_unit()
	units.refresh_units()
	units.danger_units.clear()
	grid.update_danger()
