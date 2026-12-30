class_name UnitManager extends Node3D

@onready var grid_manager: GridManager = %Grid
@export var unit_dict: Dictionary[Vector2i, Node3D]
@export var danger_units: Array[Unit] = []
@export var selected_capacity: Capacity = null
@onready var faction_data: FactionDatabase = %FactionData
@onready var tile_data: TileDatabase = %TileData

func _ready() -> void:
	update_units()
	for unit in unit_dict.values():
		update_animation(unit, "idle", 0.33)

func update_animation(unit: Node3D, animation: String, delay: float = 0, membres: Array = []) -> void:
	#Mets à jour les animations des membres de l'unité avec l'animation renseignée et un écarte de delay en secondes
	#Met à jour tous les membres si un array n'est pas renseigné
	if membres==[]: for i in range(unit.animators.size()): membres.append(i)
	for i in membres:
		if unit.animators[i].has_animation(animation):
			unit.animators[i].play(animation)
			unit.animators[i].seek(fmod(i*delay,unit.animators[i].current_animation_length))
			print("Animation du membre {int} de {unit} en {position} mis à {animation}".format({"unit": unit.unitName, "int": str(i+1), "animation": animation, "position": unit_dict.find_key(unit)}))
		else: print("Animation {anim} manquante sur le membre {int} de {unit}".format({"anim": animation, "int": str(i+1), "unit": unit.unitName}))

func update_units() -> void:
	#Récupère toutes les unités en jeu et les renseigne avec leures positions dans unit_dict
	unit_dict.clear()
	for faction in get_children(): for unit in faction.get_children():
			unit_dict[grid_manager.position_to_adress(unit.position)] = unit
			unit.infocard.update_infocard(danger_units.has(unit), unit, faction_data.get_faction_colors(unit.unitFaction)[0], faction_data.get_faction_colors(unit.unitFaction)[2])

func get_attack_range(unit: Unit, chosen_capacity: Capacity = null) -> Array[Vector2i]:
	#Renvoie une liste des intervalles de portées des attaques d'une unitée
	#Renvoie la portée d'une capacité précise si fournie
	var result: Array[Vector2i] = []
	for capacity in unit.capacitie:
		if capacity.isAttack and (capacity == chosen_capacity or not chosen_capacity):
			result.append(Vector2i(capacity.minRange, capacity.maxRange))
	return result

func move_unit(unit: Unit, tile: Vector2i) -> void:
	#Déplace une unité sur une nouvelle addresse
	unit_dict.erase(grid_manager.position_to_adress(unit.position))
	unit.position = grid_manager.adress_to_position(tile) + Vector3(0,3.125,0)
	unit_dict[tile] = unit
	unit.is_active = false

func check_victory_conditions() -> bool:
	#Renvoie True s'il n'y a plus qu'une seule faction avec des membres sinon False
	return false

func refresh_units() -> void:
	#Réinitialise l'épuisement de toutes les unités, à optimiser pour ne plus cycler parmi toutes les unités
	for unit in unit_dict.values():
		unit.is_active = true

func kill_unit(unit: Unit) -> void:
	#Supprime une unité de la partie
	print("L'unité {unit} en {position} a été tuée".format({"unit": unit.unitName, "position": unit_dict.find_key(unit)}))
	if unit.faction_IA: unit.faction_IA.remove_unit(unit)
	else: print("L'unité n'avait pas de faction assignée")
	unit_dict.erase(grid_manager.position_to_adress(unit.position))
	danger_units.erase(unit) #Potentiel bug, à tester
	unit.queue_free()
	check_victory_conditions()

func result_attack(attacker: Unit, defender: Unit, cap: Capacity, counterattack: bool = false) -> int:
	#Résout une attaque entre une unité attaquante et une unitée défenseuse, couterattack est inutile pour l'instant
	print("L'unité {attacker} en {attack_pos} a attaquée {defender} en {defend_pos}".format({"attacker": attacker.unitName, "defender": defender.unitName, "attack_pos": unit_dict.find_key(attacker), "defend_pos": unit_dict.find_key(defender)}))
	var damage: int = cap.damage
	var multi_damage: int
	var moral_loss: int = 0
	if cap.penetration < defender.armor: damage /= defender.armor - cap.penetration + 1
	if cap.isMulticible: damage *= defender.member
	damage = int(damage * (1 - (float(tile_data.get_tile(grid_manager.get_tile_type(unit_dict.find_key(defender))).cover) / 5)))
	print("Les dégâts infligés sont de {damage} avec un couverture de {cover}".format({"damage": damage, "cover": tile_data.get_tile(grid_manager.get_tile_type(unit_dict.find_key(defender))).cover}))
	for i in range(attacker.member - attacker.demoralized_member):
		multi_damage = damage
		while multi_damage != 0:
			if damage < defender.health:
				defender.health -= damage
				if damage >= defender.maxHealth * defender.fear_factor: moral_loss += 1
				multi_damage -= damage if cap.isMulticible else multi_damage
			else:
				if defender.member == 1:
					kill_unit(defender)
					return moral_loss
				else:
					defender.member -= 1
					moral_loss += 1
					multi_damage -= defender.health if cap.isMulticible else multi_damage
					defender.health = defender.maxHealth
	return moral_loss

func moral_change(unit: Unit, moral: int, is_positive: bool = false) -> void:
	#Réduit le moral d'une unité du montant donnée ou l'augmente si true en paramètre supplémentaire
	#Renvoie true si l'unité est encore active sinon fals
	print("L'unité {unit} va perdre {moral} moral".format({"unit": unit.unitName, "moral": moral}))
	#unit.damage_pop_up.spawn_label(moral, 0) #En test !
	while moral != 0 and unit.demoralized_member != (0 if is_positive else unit.member):
		if moral < unit.maxMoral - unit.moral: 
			unit.moral += moral if is_positive else - moral
			print("Le premier membre a perdu {moral} moral pour atteindre {unit_moral}".format({"moral": moral, "unit_moral": unit.moral}))
			moral = 0
		else:
			unit.demoralized_member -= 1 if is_positive else -1
			moral -= unit.moral
			unit.moral = unit.maxMoral
			print("L'unité a 1 membre de plus démoralisé, il reste {moral} moral à perdre".format({"moral": moral}))
	if unit.demoralized_member == unit.member: unit.is_active = false
	print("L'unité {unit} a maintenant {demoralized_member} membres démoralisés".format({"unit": unit.unitName, "demoralized_member": unit.demoralized_member}))
