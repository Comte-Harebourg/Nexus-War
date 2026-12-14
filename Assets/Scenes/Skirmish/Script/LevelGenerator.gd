@tool
extends Node3D

const LEVEL_PATH: String = "res://Assets/Levels/" #Chemin du fichier des levels
@onready var tile_map: GridMap = %TileMap
@onready var grid: Node3D = %Grid
@onready var unit_database: UnitDatabase = %UnitData
@onready var unit_manager: UnitManager = %Units
@onready var grid_manager: GridManager = %Grid
@export var level_index: int = 0
var level: SavedLevel

#Affiche des boutons dans l'éditeur pour lancer les fonctions
@export_tool_button("Sauvegarder le niveau", "Save") var save_button: Callable = save_level
@export_tool_button("Charger le niveau", "Load") var load_button: Callable = load_current_level
@export_tool_button("Charger le niveau sans unité", "Load") var load_button_whithout_units: Callable = load_current_level_without_units
@export_tool_button("Retirer le niveau", "Clear") var clear_button: Callable = clear_level

func _ready() -> void:
	load_level(level_index)

func _get_level_file(index: int) -> String:
	#Renvoi rapidement le chemin désiré
	return LEVEL_PATH + "Level" + str(index) + ".tres"

func _input(event: InputEvent) -> void:
	#Test de fonction
	if event.is_action("dev_test"):
		pass

func save_level() -> void:
	#Sauvegarde un level à l'index renseigné dans l'éditeur, à ne pas utiliser en dehors de l'éditeur
	level = SavedLevel.new()
	var grid_dict: Array[Dictionary] = []
	for cell: Vector3i in tile_map.get_used_cells():
		grid_dict.append({
			"id": tile_map.get_cell_item(cell),
			"position": cell,
			"rotation": tile_map.get_cell_item_orientation(cell)
		})
	level.grid_dict = grid_dict
	var unit_dict: Array[Dictionary] = []
	for spwaner: Spawner in tile_map.get_children():
		unit_dict.append({"id": spwaner.id,
		"position": Vector2i(int((spwaner.position.x-3.125)/6.25),int((spwaner.position.z-3.125)/6.25)),
		"rotation": spwaner.rotation.y})
	level.unit_dict = unit_dict
	var path: String = _get_level_file(level_index)
	var err: Error = ResourceSaver.save(level, path)
	if err == OK:
		print("Level sauvegardé avec succès : {path}".format({"path": path}))
	else:
		push_error("Échec de la sauvegarde (code %d) : %s" % [err, path])

func load_level(index, units: bool = true) -> void:
	#Charge le level de l'index en paramètre
	var path: String = _get_level_file(index)
	if not ResourceLoader.exists(path):
		push_warning("Level introuvable : " + path)
		return
	level = ResourceLoader.load(path) as SavedLevel
	if level:
		print("Level {index} chargé avec succès".format({"index": index}))
		clear_level()
		load_tilemap()
		if units: load_units()

func load_current_level():
	#Fonction servant uniquement au bouton de l'éditeur
	load_level(level_index)

func load_current_level_without_units():
	#Fonction servant uniquement au bouton de l'éditeur
	load_level(level_index, false)

func load_tilemap() -> void:
	#Génère la Gridmap selon le level chargé
	for cell_data: Dictionary in level.grid_dict:
		tile_map.set_cell_item(
			cell_data["position"],
			cell_data["id"],
			cell_data["rotation"]
		)

func load_units() -> void:
	#Instanite chaque unité du niveau en modifiant ses statiqtiques si besoin et en les rajoutant en tant qu'enfant de leurs factions
	for unit_data in level.unit_dict:
		var unit_instance = unit_database.get_unit_instance(unit_data["id"]).instantiate()
		var unit: Unit = unit_instance
		unit.position = Vector3(unit_data["position"].x * 6.25 + 3.125,6.25,unit_data["position"].y * 6.25 + 3.125)
		unit.rotate_y(unit_data["rotation"]) #Ne fais rien visiblement et ne comprend pas pourquoi
		unit_manager.unit_dict[unit_data["position"]] = unit
		for stat in unit_data.keys():
			if stat not in ["id","position","rotation"]: unit.set_stat(stat, unit_data[stat])
		var faction: String = unit.unitFaction
		if unit_manager.find_child(faction):
			unit_manager.find_child(faction).add_child(unit_instance)

func clear_level() -> void:
	#Retire la Gridmap
	tile_map.clear()
	for faction in unit_manager.get_children(): for unit in faction.get_children():
			unit.queue_free()
