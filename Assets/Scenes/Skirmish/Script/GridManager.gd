class_name GridManager extends Node3D

@onready var camera: Camera3D = %Camera
@onready var tile_map: GridMap = %TileMap
@onready var cursor: AnimatedSprite3D = %Cursor
@onready var grid_shader: MeshInstance3D = %GridShader
@onready var tile_database: TileDatabase = %TileData
@onready var faction_data: FactionDatabase = %FactionData
@onready var unit_manager: UnitManager = %Units
@onready var skirmish: Node3D = $".."
@onready var ui: CanvasLayer = %UI
@onready var tile_colors: Array[Color] = [
Color.GREEN, #0: interact
Color.BLUE, #1: move
Color.DARK_BLUE, #2: occupied_move
Color.RED, #3: occupied_attack
Color.DARK_RED, #4: attack
Color.DARK_GREEN, #5: occupied_interact
Color.ORANGE_RED, #6: move_danger
Color.DARK_ORANGE #7: attack_danger
]
var grid_size: Vector2i
var grid_origin: Vector2i
var _data_image: Image
var _data_texture: ImageTexture
var _shader_material: ShaderMaterial
var _channels: Array[Array]
var _dirty_cell: Dictionary[int, bool] #Contient les index des tuiles à mettre à jour
var _selected_unit #Vector2i ou null
var cursor_free: bool = true
var selected_tile #Vector2i ou null
var capacity_targeting #Vector2i ou null
var test #Vector2i ou null

func _ready() -> void:
	#Initialisation du GridManager
	var rect: Rect2i = get_gridmap_rect(tile_map)
	grid_origin = rect.position
	grid_size = rect.size
	grid_shader.scale = Vector3(grid_size.x, 1, grid_size.y)
	_setup()
	cursor.alpha_cut = SpriteBase3D.ALPHA_CUT_DISCARD
	cursor.render_priority = 1

func _input(event: InputEvent) -> void:
	#Logique de clic de la souris sur la grille
	#Oui c'est le bordel mais la moitié du jeu tient là dedans
	
	#Clic droit
	if event.is_action("right_mouse_click") and event.is_pressed():
		
		#UI bloquant
		if ui.ui_displayed:
			ui.hide_action_ui()
			clear_channel([0,1,2,3,4,5])
			unselect_tile()
			if _selected_unit:
				show_range(_selected_unit)
		
		elif capacity_targeting:
			ui.show_action_ui( _selected_unit)
			clear_channel([0,1,2,3,4,5])
			show_attack_range(_selected_unit, [selected_tile])
			unit_manager.selected_capacity = null
		
		#Pas d'UI bloquant
		else: unselect_unit()
	
	#Souris en mouvement
	if InputEventMouseMotion:
		var address = get_tile_adress_under_mouse()
		if is_legal_tile(address):
			if cursor_free:
				cursor.position = adress_to_position(address) + Vector3(0,3.2,0)
				ui.show_tile_ui(get_tile_type(address))
		else:
			if cursor_free:
				cursor.position = Vector3(0,0,0)
				ui.hide_tile_ui()
	
	#Clic gauche
	if event.is_action("left_mouse_click") and event.is_pressed():
		var address = get_tile_adress_under_mouse()
		
		#Case valide, UI pas bloquant et tour du joueur
		if is_legal_tile(address) and not ui.ui_displayed and skirmish.player_faction==skirmish.turn_faction:
			
			#Unité sélectionnée
			if _selected_unit:
				
				#Case bleue
				if _channels[1][address_to_index(address)]:
					select_tile(address)
					ui.show_action_ui( _selected_unit)
					clear_channel([0,1,2,3,4,5])
					show_attack_range(_selected_unit, [address])

				 #Case rouge
				elif _channels[3][address_to_index(address)]:
					
					#Capacité sélectionnée, attaque
					if unit_manager.selected_capacity: if unit_manager.selected_capacity.isAttack:
							unit_manager.moral_change(unit_manager.unit_dict[address], 
							unit_manager.result_attack(_selected_unit, unit_manager.unit_dict[address], unit_manager.selected_capacity))
							if unit_manager.unit_dict.has(address): unit_manager.unit_dict[address].infocard.update_infocard()
							if _selected_unit:
								_selected_unit.infocard.update_infocard()
								wait_selected_unit()
							

				#Pas case bleue ou case rouge
				else: unselect_unit()
			
			#Pas d'unité sélectionnée
			else:
				
				#Unité
				if unit_manager.unit_dict.has(address):
					var unit: Unit = unit_manager.unit_dict[address]
					
					#Unité alliée et active
					if unit.unitFaction == skirmish.player_faction and unit.is_active:
						select_unit(unit)
					
					#Unité ennemie
					elif unit.unitFaction != skirmish.player_faction:
						
						#Danger affiché
						if unit_manager.danger_units.has(unit): hide_danger(unit)
						
						#Danger pas affiché
						else:
							show_danger(unit)
							update_highlights()

				#Pas unité
				else:
					select_tile(address)
					ui.show_action_ui()

func _setup() -> void:
	#Mets en place le fonctionnement du shader, il vaudrait mieux ne pas y toucher
	_data_image = Image.create_empty(grid_size.x, grid_size.y, false, Image.FORMAT_RGBA8)
	_data_texture = ImageTexture.create_from_image(_data_image)
	_channels = []
	_dirty_cell = {}
	for i: int in range(tile_colors.size()):
		var arr: Array[bool] = []
		arr.resize(grid_size.x * grid_size.y)
		_channels.append(arr)
	_shader_material = grid_shader.get_active_material(0) as ShaderMaterial
	_shader_material.set_shader_parameter("color_data_map", _data_texture)
	_shader_material.set_shader_parameter("map_size", grid_size)
	update_highlights()

func show_range(unit: Unit) -> void:
	#Affiche sur les channels 0-5 la portée d'une unité depuis l'addresse renseignée
	var research: Dictionary[String, FactionTiles] = separate_by_faction(pathfinding(unit_manager.unit_dict.find_key(unit), unit))
	var blue_tiles: Array[Vector2i] = [unit_manager.unit_dict.find_key(unit)]
	if research.has(""): for blue in research[""].tiles: blue_tiles.append(blue)
	if research.has(unit.unitFaction):
		var dark_blue_tiles: Array[Vector2i] = research[unit.unitFaction].tiles
		set_higlight(2, dark_blue_tiles)
	set_higlight(1, blue_tiles)
	show_attack_range(unit, blue_tiles)

func show_attack_range(unit: Unit, tiles: Array[Vector2i] = [unit_manager.unit_dict.find_key(unit)], capacity: Capacity = null) -> void:
	#Affiche la portée d'attaque d'une unité depuis sa case actuelle ou les cases fournies
	#Affiche la portée de la capacité d'attaque fournie ou de toutes ses attaques
	var attack_tiles: Array[Vector2i] = []
	for tile in tiles:
		for rng in unit_manager.get_attack_range(unit, capacity):
			for attack in get_tiles_in_range(tile, rng.x, rng.y):
				attack_tiles.append(attack)
	var research_attack: Dictionary[String, FactionTiles] = separate_by_faction(attack_tiles)
	if research_attack.has(""):
		set_higlight(4, research_attack[""].tiles)
		research_attack.erase("")
		if (research_attack.has(unit.unitFaction)):
			research_attack.erase(unit.unitFaction)
		for faction in research_attack.values():
			set_higlight(3, faction.tiles)
	update_highlights()

func show_danger(unit: Unit) -> void:
	#Affiche la portée d'une unité ennemie à l'addresse renseignée sur les channels 6 et 7
	#Ne mets pas à jour le shader
	unit.infocard.update_infocard(true)
	if not unit_manager.danger_units.has(unit): unit_manager.danger_units.append(unit)
	var orange_tiles: Array[Vector2i] = pathfinding(unit_manager.unit_dict.find_key(unit), unit)
	set_higlight(6, orange_tiles)
	show_attack_danger(unit, orange_tiles)

func show_attack_danger(unit: Unit, tiles: Array[Vector2i] = [unit_manager.unit_dict.find_key(unit)]) -> void:
	#Affiche la portée d'une unité ennemie depuis sa position actuelle ou depuis les addresses renseignées
	#Ne mets pas à jour le shader
	var dark_orange_tiles: Array[Vector2i] = []
	for tile in tiles:
		for rng in unit_manager.get_attack_range(unit):
			for attack in get_tiles_in_range(tile, rng.x, rng.y):
				dark_orange_tiles.append(attack)
	set_higlight(7, dark_orange_tiles)

func hide_danger(unit: Unit) -> void:
	#Cache la portée d'attaque d'une unité ennemie sur les channels 6 et 7 puis mets à jour le danger
	unit.infocard.update_infocard(false)
	unit_manager.danger_units.erase(unit)
	update_danger()

func update_danger() -> void:
	#Mets à jour l'affichage de la portée de danger des unités sur les channels 6 et 7
	clear_channel([6,7])
	for unit in unit_manager.danger_units:
		show_danger(unit)
	update_highlights()

func select_tile(address: Vector2i) -> void:
	#Sélectionne une addresse valide et bloque le curseur à son emplacement
	selected_tile = address
	cursor.position = adress_to_position(address) + Vector3(0,3.2,0)
	cursor_free = false
	print("Tuile {selected_tile} sélectionnée".format({"selected_tile": selected_tile}))

func unselect_tile() -> void:
	#Libère le curseur et et la tuile sélectionnée, à surveiller car plusieurs appels inutiles
	if selected_tile: print("Tuile {selected_tile} désélectionnée".format({"selected_tile": selected_tile}))
	selected_tile = null
	cursor_free = true

func select_unit(unit: Unit) -> void:
	#Sélectionne l'unité donnée en paramètre et affiche sa portée
	print("{_selected_unit} en {position} sélectionnée".format({"_selected_unit": unit.unitName, "position": unit_manager.unit_dict.find_key(unit)}))
	_selected_unit = unit
	show_range(unit)

func unselect_unit() -> void:
	#Libère l'unité sélectionnée et réinitialise les channels, il faudra éviter de libérer les channels oranges
	if _selected_unit: print("{_selected_unit} en {position} désélectionnée".format({"_selected_unit": _selected_unit.unitName, "position": unit_manager.unit_dict.find_key(_selected_unit)}))
	_selected_unit = null
	clear_channel([0,1,2,3,4,5])
	update_highlights()
	unselect_tile()

func clear_channel(channel_array: Array[int]) -> void:
	#Réinitialise les channels aux indexes dans l'array fourni
	for channel_index in channel_array:
		for index: int in range(grid_size.x * grid_size.y):
			if _channels[channel_index][index]:
				_dirty_cell.set(index, true)
		_channels[channel_index].fill(false)

func clear_all_channel() -> void:
	#Réinitialise un channel en fonction de son index, ne change pas la couleur
	for channel_index in range(_channels.size()):
		for index: int in range(grid_size.x * grid_size.y):
			if _channels[channel_index][index]:
				_dirty_cell.set(index, true)
		_channels[channel_index].fill(false)

func set_higlight(channel_index: int, tiles: Array[Vector2i], on: bool = true) -> void:
	#Modifie la valeur d'un index d'un channel, ne change pas la couleur
	for address: Vector2i in tiles:
		if is_legal_tile(address):
			var index: int = address_to_index(address)
			_channels[channel_index][index] = on
			_dirty_cell.set(index, true)

func set_tile_color(address: Vector2i, color: Color) -> void:
	#Pour changer la couleur d'une tuile directement, il faut quand même appeler _data_texture.update(_data_image)
	var local: Vector2i = address - grid_origin
	if local.x >= 0 and local.y >= 0 and local.x < grid_size.x and local.y < grid_size.y:
		_data_image.set_pixel(local.x, local.y, color)

func update_highlights() -> void:
	#Mets à jour la grille pour s'accorder aux valeurs des channels
	if _dirty_cell.is_empty(): return
	for index: int in _dirty_cell:
		var color: Color = Color.TRANSPARENT
		for channel_index: int in range(_channels.size()):
			if _channels[channel_index][index]:
				color = tile_colors[channel_index]
				break
		set_tile_color(index_to_adress(index), color)
	_data_texture.update(_data_image)
	_dirty_cell.clear()

func wait_selected_unit() -> void:
	#Action Attendre pour l'unité sélectionné
	print("{_selected_unit} s'est déplacé de {start} à {end}".format({"_selected_unit": _selected_unit.unitName, "start": unit_manager.unit_dict.find_key(_selected_unit), "end": selected_tile}))
	unit_manager.move_unit(_selected_unit, selected_tile)
	unselect_unit()
	ui.hide_action_ui()
	unselect_tile()

func button_capacity_1() -> void:
	#Lance la capacité attachée au bouton d'action 1
	if _selected_unit and selected_tile: if _selected_unit.capacitie.size()>0:
			var cap: Capacity = _selected_unit.capacitie[0]
			print(cap.capacity_name)
			capacity_targeting = true
			clear_channel([0,1,2,3,4,5])
			show_attack_range(_selected_unit, [selected_tile], cap)
			ui.hide_action_ui()
			unit_manager.selected_capacity = cap

func button_capacity_2() -> void:
	#Lance la capacité attachée au bouton d'action 2
	if _selected_unit: if _selected_unit.capacitie.size()>1:
			var cap: Capacity = _selected_unit.capacitie[1]
			print(cap.capacity_name)
			capacity_targeting = true
			clear_channel([0,1,2,3,4,5])
			show_attack_range(_selected_unit, [selected_tile], cap)
			ui.hide_action_ui()
			unit_manager.selected_capacity = cap

func button_capacity_3() -> void:
	#Lance la capacité attachée au bouton d'action 3
	if _selected_unit: if _selected_unit.capacitie.size()>2:
			var cap: Capacity = _selected_unit.capacitie[2]
			print(cap.capacity_name)
			capacity_targeting = true
			clear_channel([0,1,2,3,4,5])
			show_attack_range(_selected_unit, [selected_tile], cap)
			ui.hide_action_ui()
			unit_manager.selected_capacity = cap

func get_tile_adress_under_mouse() -> Vector2i:
	#Tire un Rayon depuis la caméra pour récupérer la tuile en dessous de la souris
	#renvoie la position si elle existe sinon Vector2i.MIN
	var space_state: PhysicsDirectSpaceState3D = get_world_3d().direct_space_state
	var mouse_pos: Vector2 = get_viewport().get_mouse_position()
	var origin: Vector3 = camera.project_ray_origin(mouse_pos)
	var end: Vector3 = origin + camera.project_ray_normal(mouse_pos) * 1000
	var query: PhysicsRayQueryParameters3D = PhysicsRayQueryParameters3D.create(origin, end)
	query.collision_mask = %Collision.collision_layer #À changer lorsque l'on implémentera d'autres éléments d'interface
	query.collide_with_areas = true
	var result: Dictionary = space_state.intersect_ray(query)
	if result.has("position"):
		var pos: Vector3 = result["position"]
		var adress = position_to_adress(pos)
		if is_legal_tile(adress): return adress
	return Vector2i.MIN

func position_to_adress(world_pos: Vector3) -> Vector2i:
	#Transforme une positon dans l'espace en une adresse de grille
	var cell: Vector3i = tile_map.local_to_map(tile_map.to_local(world_pos))
	return Vector2i(cell.x, cell.z)

func adress_to_position(adress: Vector2i) -> Vector3:
	#Transforme une adresse de grille en une position dans l'espace
	return tile_map.to_global(tile_map.map_to_local(Vector3i(adress.x, 0, adress.y)))

func address_to_index(address: Vector2i) -> int:
	#Tranforme une adresse en index pour les channels de tuiles
	var local: Vector2i = address - grid_origin
	return local.y * grid_size.x + local.x

func index_to_adress(index: int) -> Vector2i:
	#Donne l'adresse de la tuile depuis l'index d'un channel
	@warning_ignore("integer_division")
	return Vector2i(index % grid_size.x, index / grid_size.x) + grid_origin

func get_gridmap_rect(grid_map: GridMap) -> Rect2i:
	#Renvoie le Rect de la GridMap pour calculer ses dimensions et origine
	var cells: Array[Vector3i] = grid_map.get_used_cells()
	if cells.is_empty():
		return Rect2i()
	var min_c := Vector2i(cells[0].x, cells[0].z)
	var max_c := min_c
	for c: Vector3i in cells:
		min_c.x = mini(min_c.x, c.x)
		min_c.y = mini(min_c.y, c.z)
		max_c.x = maxi(max_c.x, c.x)
		max_c.y = maxi(max_c.y, c.z)
	return Rect2i(min_c, max_c - min_c + Vector2i.ONE)

func is_legal_tile(address: Vector2i) -> bool:
	#Renvoie true si l'addresse correspond à une tuile de la tile_map sinon false
	var local: Vector2i = address - grid_origin
	if local.x >= 0 and local.y >= 0 and local.x < grid_size.x and local.y < grid_size.y:
		return tile_map.get_cell_item(Vector3(address.x,0,address.y)) != GridMap.INVALID_CELL_ITEM
	return false

func set_borders_visible(visibility: bool) -> void:
	#Active/désactive les bordures du shader de la grille, pas encore tester
	_shader_material.set_shader_parameter("show_borders", visibility)

func get_neigbhors(origin: Vector2i) -> Array[Vector2i]:
	#Renvoie une liste des voisins des tuiles d'une adresse origin
	var neigbhors: Array[Vector2i] = []
	var directions: Array[Vector2i] = [origin + Vector2i.UP, origin + Vector2i.DOWN, origin + Vector2i.LEFT, origin + Vector2i.RIGHT]
	for address in directions:
		if is_legal_tile(address): neigbhors.append(address)
	return neigbhors

func get_tile_type(address: Vector2i) -> String:
	#Renvoie le nom de la tuile à l'adresse donnée, ne vérifie pas la légalité de l'adresse
		return tile_map.mesh_library.get_item_name(tile_map.get_cell_item(Vector3(address.x,0,address.y)))

func get_move_type(address: Vector2i) -> String:
	#Renvoie le movetype de la tuile à l'adresse donnée, ne vérifie pas la légalité de l'adresse
	return tile_database.get_tile(tile_map.mesh_library.get_item_name(tile_map.get_cell_item(Vector3(address.x,0,address.y)))).move_type

func pathfinding(origin: Vector2i, unit: Unit) -> Array[Vector2i]:
	#Renvoie toutes les adresses atteignables depuis origin (incluse) par une certaine unité
	#Le coût d'une case est move_dict[move_type], les types absents de move_dict sont infranchissables
	var speed: float = unit.speed
	var move_dict: Dictionary[String, float] = unit.move_dict
	var faction: String = unit.unitFaction
	var reachable: Array[Vector2i] = []
	if not is_legal_tile(origin): return reachable
	var costs: Dictionary[Vector2i, float] = {origin: 0.0}
	var visited: Dictionary[Vector2i, bool] = {}
	var frontier: Array[Vector2i] = [origin]
	while not frontier.is_empty():
		#Récupère la case de la frontière avec le coût le plus faible
		var best_index: int = 0
		for i: int in range(1, frontier.size()):
			if costs[frontier[i]] < costs[frontier[best_index]]:
				best_index = i
		var current: Vector2i = frontier[best_index]
		frontier.remove_at(best_index)
		if visited.has(current): continue
		visited[current] = true
		reachable.append(current)
		for neighbor: Vector2i in get_neigbhors(current):
			if visited.has(neighbor): continue
			var move_type: String = get_move_type(neighbor)
			if not move_dict.has(move_type): continue #Terrain infranchissable
			if unit_manager.unit_dict.has(neighbor): #Faction ennemie
				if unit_manager.unit_dict[neighbor].unitFaction != faction: continue
			var new_cost: float = costs[current] + move_dict[move_type]
			if new_cost > speed: continue
			if not costs.has(neighbor) or new_cost < costs[neighbor]:
				costs[neighbor] = new_cost
				frontier.append(neighbor)
	return reachable

class FactionTiles:
	#Nested Type pour separate_by_faction et get_all_unit_attacks, ne sert à rien d'autre
	var tiles: Array[Vector2i] = []

func separate_by_faction(tiles: Array[Vector2i]) -> Dictionary[String, FactionTiles]:
	#Prends une liste de tuiles et les trient des des dictionnaires en fonction des factions des unités qui s'y trouvent
	#Les tuiles sans unités vont sous la clée ""
	var result: Dictionary[String, FactionTiles] = {}
	for tile in tiles:
		var faction := ""
		if unit_manager.unit_dict.has(tile):
			faction = unit_manager.unit_dict[tile].unitFaction
		if not result.has(faction):
			result[faction] = FactionTiles.new()
		result[faction].tiles.append(tile)
	return result

func get_tiles_in_range(origin: Vector2i, maxRange: int, minRange: int = 0) -> Array[Vector2i]:
	#Renvoie une liste des addresses légales situées entre minRange et maxRange d'une addresse d'origine
	#À optimiser
	if minRange>maxRange: #Évite les typos
		var temp: int = maxRange
		maxRange = minRange
		minRange = temp
	var indices: Array[Vector2i] = []
	var result: Array[Vector2i] = []
	for i in range(maxRange+1):
		if (maxRange-i>=minRange):
			indices.append(Vector2i(maxRange-i,0))
			if (i!=maxRange):
				indices.append(Vector2i(-(maxRange-i),0))
		for j in range(1,i+1):
			if (maxRange-i+j>=minRange):
				indices.append(Vector2i(maxRange-i,j))
				indices.append(Vector2i(maxRange-i,-j))
				if (i!=maxRange):
					indices.append(Vector2i(-(maxRange-i),j))
					indices.append(Vector2i(-(maxRange-i),-j))
	for i in indices:
		if is_legal_tile(origin+i):
			result.append(origin+i)
	return result

func get_all_unit_moves(unit: Unit) -> Array[Vector2i]:
	#Renvoie les adresses de toutes les cases sur lesquelles l'unité données peut se rendre
	var research: Dictionary[String, FactionTiles] = separate_by_faction(pathfinding(unit_manager.unit_dict.find_key(unit), unit))
	var blue_tiles: Array[Vector2i] = [unit_manager.unit_dict.find_key(unit)]
	if research.has(""): for blue in research[""].tiles: blue_tiles.append(blue)
	return blue_tiles
	
func get_all_unit_attacks(unit: Unit, tiles: Array[Vector2i] = [unit_manager.unit_dict.find_key(unit)]) -> Dictionary[Capacity, FactionTiles]:
	#Renvoie un dictionnaire de toutes les adresses atteignables par les capacités de l'unité fournie depuis les cases données
	var red_tiles: Dictionary[Capacity, FactionTiles] = {}
	for capa: Capacity in unit.capacitie:
		if not capa.isAttack: break
		var capa_range: Vector2i = unit_manager.get_attack_range(unit, capa)[0]
		var target: FactionTiles = FactionTiles.new()
		red_tiles[capa] = target
		for tile: Vector2i in tiles:
			for attack_tile: Vector2i in get_tiles_in_range(tile, capa_range.y, capa_range.x):
				if unit_manager.unit_dict.has(attack_tile): if unit_manager.unit_dict[attack_tile].unitFaction != unit.unitFaction:
					red_tiles[capa].tiles.append(tile)
					break
	return red_tiles
