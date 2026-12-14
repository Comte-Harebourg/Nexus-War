class_name Faction_IA extends Node3D

@onready var unit_manager: UnitManager = %Units
@onready var skirmish: Node3D = $"../.."
@onready var grid_manager: GridManager = %Grid
@export var unit_list: Array[Unit]
var faction_AI: String

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	#Initialisation de l'IA
	update_faction()

func update_faction() -> void:
	#Récupère tous les enfants du noeud faction comme unités et prends le nom du noeud
	faction_AI = self.name
	unit_list.clear()
	for unit: Unit in get_children(): if unit.unitFaction == faction_AI:
			unit_list.append(unit)
			unit.faction_IA = self #Provoque parfois une erreur dans léditeur mais ne cause aucun problème
			print("{UnitName} en {position} a été ajouté à la faction {faction}".format({"UnitName": unit.unitName, "faction": faction_AI, "position": unit_manager.unit_dict.find_key(unit)}))

func remove_unit(unit: Unit) -> void:
	#Supprime l'occurence de l'unité donnée dans la liste des unités de la faction
	if unit_list.has(unit): unit_list.erase(unit)

func proceed_turn() -> void:
	#Cycle parmi les unités de la faction pour les jouer, pour l'instant se déplace aléatoirement aléatoirement sans attaquer
	var unit_to_play: Array[Unit] = unit_list.duplicate()
	for unit in unit_to_play:
		if unit: if unit.is_active:
			print("{UnitName} en {position} va être joué par l'IA".format({"UnitName": unit.unitName, "position": unit_manager.unit_dict.find_key(unit)}))
			var blue_tiles: Array[Vector2i] = grid_manager.get_all_unit_moves(unit)
			var red_tiles = grid_manager.get_all_unit_attacks(unit, blue_tiles) #FactionTiles étant un NestedType propre au GridManager, il n'est pas possible de préciser le type de cette variable
			unit_manager.move_unit(unit, blue_tiles.pick_random())
	skirmish._on_end_turn_pressed()
