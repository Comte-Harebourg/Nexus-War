class_name Unit extends Node3D

@export var unitName: String
@export var unitFaction: String
@export var speed: int
@export var vision: int
@export var camo: int
@export var maxMember: int
@export var member: int
@export var maxHealth: int
@export var health: int
@export var maxArmor: int
@export var armor: int
@export var maxMoral: int
@export var moral: int
@export var fear_factor: float
@export var demoralized_member: int = 0
@export var move_dict: Dictionary[String, float]
@export var animators: Array[AnimationPlayer]
@export var capacitie: Array[Capacity]
@export var icon: Texture2D
@export var is_active: bool = true
@export var infocard: Infocard
@export var faction_IA: Faction_IA
@export var damage_pop_up: DamagePopUp
