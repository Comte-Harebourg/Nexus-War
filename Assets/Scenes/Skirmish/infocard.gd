class_name Infocard extends Node3D

@onready var main: Sprite3D = %Main
@onready var icon: Sprite3D = %Icon
@onready var moral_label: Label3D = %MoralLabel
@onready var member_label: Label3D = %MemberLabel
@onready var armor_label: Label3D = %ArmorLabel
@onready var health_bar: ProgressBar = %HealthBar
@onready var camera: Camera3D
@export var unit: Unit

func _ready() -> void:
	camera = get_viewport().get_camera_3d()

func update_infocard(new_unit: Unit = null) -> void:
	#Mets à jour l'infocarte avec les nouvelle informations de l'unité où avec celle qui est donnée en paramètre
	if new_unit:
		unit = new_unit
		icon.texture = unit.icon
	moral_label.text = str(unit.moral + unit.maxMoral * (unit.member - unit.demoralized_member))
	member_label.text = str(unit.member)
	armor_label.text = str(unit.armor)
	health_bar.value = float(unit.health + unit.maxHealth * (unit.member - 1)) / float(unit.maxHealth * unit.maxMember) * 100

func _process(delta: float) -> void:
	if camera:
		main.rotation = Vector3(camera.global_transform.basis.get_euler().x, camera.global_transform.basis.get_euler().y, 0)
