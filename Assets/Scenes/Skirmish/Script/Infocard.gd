class_name Infocard extends Node3D

@onready var main: TextureRect = %Main
@onready var icon: TextureRect = %Icon
@onready var moral_label: Label = %MoralLabel
@onready var member_label: Label = %MemberLabel
@onready var armor_label: Label = %ArmorLabel
@onready var health_bar: ProgressBar = %HealthBar
@onready var camera: Camera3D
@export var unit: Unit

func _ready() -> void:
	camera = get_viewport().get_camera_3d()

#func _process(delta: float) -> void:
	#Accorde la taille de l'infoacrte par rapport à la distance de la caméra
	#if camera: if camera.get_parent().get_parent().get_parent().zoom_target:
	#	var zoom: float = 10 #+ (camera.get_parent().get_parent().get_parent().zoom_target)/6
	#	print(zoom)
	#	print(scale)
	#	scale = Vector3(zoom, zoom, zoom)
	#else: print("Caméra non trouvée par l'infocarte de {unitName}".format({"unitName": unit.unitName}))

func update_infocard(danger: bool = true if main.material.get_shader_parameter("output_palette_array")[2] == Color(0.875, 0.443, 0.149, 1.0) else false, new_unit: Unit = null, primary_color: Color = main.material.get_shader_parameter("output_palette_array")[0], secondary_color = main.material.get_shader_parameter("output_palette_array")[1]) -> void:
	#Mets à jour l'infocarte avec les nouvelle informations de l'unité où avec celle qui est donnée en paramètre
	if new_unit:
		unit = new_unit
		icon.texture = unit.icon
	moral_label.text = str(unit.moral + unit.maxMoral * (unit.member - unit.demoralized_member))
	member_label.text = str(unit.member)
	armor_label.text = str(unit.armor)
	health_bar.value = float(unit.health + unit.maxHealth * (unit.member - 1)) / float(unit.maxHealth * unit.maxMember) * 100
	main.material.set_shader_parameter("output_palette_array", [primary_color,secondary_color,Color(0.875, 0.443, 0.149, 1.0) if danger else Color(0,0,0,0)])
