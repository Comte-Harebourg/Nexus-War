extends Node

var config = ConfigFile.new()

var err = config.load("res://Assets/Scenes/Menu/saved_values.cfg")

@onready var show_grid: CheckBox = %show_grid
@onready var animations_speed: HSlider = %animations_speed
@onready var aberrion: Button = %Aberrion
@onready var oromund: Button = %Oromund
@onready var seranna: Button = %Seranna
@onready var speed_label: Label = %speed_label

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	for joueur in config.get_sections():
		var faction = config.get_value(joueur,"faction")
		config.set_value(joueur, "faction", faction)
		seranna.set_pressed_no_signal(true) if faction == "Seranna" else seranna.set_pressed_no_signal(false)
		oromund.set_pressed_no_signal(true) if faction == "Oromund" else oromund.set_pressed_no_signal(false)
		aberrion.set_pressed_no_signal(true) if faction == "Aberrion" else aberrion.set_pressed_no_signal(false)
		var vitesse = config.get_value(joueur,"vitesse")
		config.set_value(joueur, "vitesse", vitesse)
		animations_speed.set_value_no_signal(vitesse)
		speed_label.text = str(vitesse)
		var grille = config.get_value(joueur,"grille")
		config.set_value(joueur, "grille", grille)
		show_grid.set_pressed_no_signal(grille)

func _on_speed_change(change: bool) -> void:
	if change: speed_label.text = str(animations_speed.value)

func _on_quit_pressed() -> void:
	get_tree().change_scene_to_file("res://Assets/Scenes/Menu/menu_0.tscn")


func _on_default_values_pressed() -> void:
	var err = config.load("res://Assets/Scenes/Menu/basics_values.cfg")
	print("Valeurs par défaut chargées")
	for joueur in config.get_sections():
		var faction = config.get_value(joueur,"faction")
		config.set_value(joueur, "faction", faction)
		seranna.set_pressed_no_signal(true) if faction == "Seranna" else seranna.set_pressed_no_signal(false)
		oromund.set_pressed_no_signal(true) if faction == "Oromund" else oromund.set_pressed_no_signal(false)
		aberrion.set_pressed_no_signal(true) if faction == "Aberrion" else aberrion.set_pressed_no_signal(false)
		var vitesse = config.get_value(joueur,"vitesse")
		config.set_value(joueur, "vitesse", vitesse)
		animations_speed.set_value_no_signal(vitesse)
		var grille = config.get_value(joueur,"grille")
		config.set_value(joueur, "grille", grille)
		show_grid.set_pressed_no_signal(grille)


func _on_values_saving_pressed() -> void:
	print("Valeurs sauvegardées")
	config.save("res://Assets/Scenes/Menu/saved_values.cfg")


func _on_seranna_toggled(toggled_on: bool) -> void:
	config.set_value("Joueur", "faction", "Seranna")


func _on_aberrion_toggled(toggled_on: bool) -> void:
	config.set_value("Joueur", "faction", "Aberrion")


func _on_oromund_toggled(toggled_on: bool) -> void:
	config.set_value("Joueur", "faction", "Oromund")


func _on_animations_speed_value_changed(value: float) -> void:
	config.set_value("Joueur", "vitesse", value)


func _on_show_grid_toggled(toggled_on: bool) -> void:
	config.set_value("Joueur", "grille", toggled_on)
