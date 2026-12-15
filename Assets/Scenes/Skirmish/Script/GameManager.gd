extends Node3D

@export var turn: int = 1
@export var player_faction: String
@export var turn_faction: String
@export var factions: Array[String]
@onready var unit_manager: UnitManager = %Units
@onready var ui: CanvasLayer = %UI
@onready var grid: GridManager = %Grid

func _ready() -> void:
	#Initialisation de la partie, fixe la faction du jouer pour l'instant
	for faction in unit_manager.get_children():
		factions.append(faction.name)
		print("Faction {faction} ajoutée à la partie".format({"faction": faction.name}))
	turn_faction=factions[turn%factions.size()-1]
	print("Début du tour {turn} de la faction {faction}".format({"turn": turn, "faction": turn_faction}))
	player_faction = turn_faction
	ui.update_faction_ui(turn, turn_faction)
	ui.change_ui_colors(turn_faction)
	await ui.play_turn_animation(turn)

func _on_end_turn_pressed() -> void:
	#Procède au prochain tour de la partie, est activé par le bouton fin d
	turn+=1
	for unit in unit_manager.get_child(factions.find(turn_faction)).get_children():
		unit.moral = unit.maxMoral
		unit.demoralized_member = 0
		print("Moral de {unit} en {position} rafraichi".format({"unit": unit.unitName, "position": unit_manager.unit_dict.find_key(unit)}))
	turn_faction=factions[turn%factions.size()-1]
	print("Début du tour {turn} de la faction {faction}".format({"turn": turn, "faction": turn_faction}))
	#player_faction = turn_faction
	ui.update_faction_ui(turn, turn_faction)
	ui.hide_action_ui()
	grid.unselect_unit()
	unit_manager.refresh_units()
	unit_manager.danger_units.clear()
	grid.update_danger()
	ui.change_ui_colors(turn_faction)
	await ui.play_turn_animation(turn)
	if turn_faction != player_faction: if unit_manager.find_child(turn_faction):
				print("C'est au tour de l'IA de {turnFaction}".format({"turnFaction": turn_faction}))
				unit_manager.find_child(turn_faction).proceed_turn()
