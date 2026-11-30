class_name UnitManager extends Node3D

@onready var grid_manager: GridManager = %Grid
@export var unit_dict: Dictionary[Vector2i, Node3D]
@export var danger_units: Array[Unit] = []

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
		else: print("Animation {anim} manquante sur le membre {int} de {unit}".format({"anim": animation, "int": str(i+1), "unit": unit.unitName}))

func update_units() -> void:
	#Récupère toutes les unités en jeu et les renseigne avec leures positions dans unit_dict
	unit_dict.clear()
	for faction in get_children(): for unit in faction.get_children():
			unit_dict[grid_manager.position_to_adress(unit.position)] = unit
			unit.infocard.update_infocard(unit)

func get_attack_range(unit: Unit) -> Array[Vector2i]:
	var result: Array[Vector2i] = []
	for capacity in unit.capacitie:
		if capacity.isAttack:
			result.append(Vector2i(capacity.minRange, capacity.maxRange))
	return result

func move_unit(unit: Unit, tile: Vector2i) -> void:
	unit_dict.erase(grid_manager.position_to_adress(unit.position))
	unit.position = grid_manager.adress_to_position(tile) + Vector3(0,3.125,0)
	unit_dict[tile] = unit
	unit.is_active = false

func refresh_units() -> void:
	for unit in unit_dict.values():
		unit.is_active = true
