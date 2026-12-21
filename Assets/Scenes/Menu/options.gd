extends Node

var config = ConfigFile.new()
var err = config.load("res://Assets/Scenes/Menu/saved_values.cfg")

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass

func _on_quit_pressed() -> void:
	get_tree().change_scene_to_file("res://Assets/Scenes/Menu/menu_0.tscn")


func _on_default_values_pressed() -> void:
	var err = config.load("res://Assets/Scenes/Menu/basics_values.cfg")
	for joueur in config.get_sections():
		var faction = config.get_value(joueur,"faction")
		config.set_value(joueur, "faction", faction)
		var vitesse = config.get_value(joueur,"vitesse")
		config.set_value(joueur, "vitesse", vitesse)
		var grille = config.get_value(joueur,"grille")
		config.set_value(joueur, "grille", grille)


func _on_values_saving_pressed() -> void:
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


#var config = ConfigFile.new()

# Stocker quelques valeurs.
#config.set_value("Joueur1", "nom_joueur", "Jean")
#config.set_value("Joueur1", "meilleur_score", 10)
#config.set_value("Joueur2", "nom_joueur", "V3geta")
#config.set_value("Joueur2", "meilleur_score", 9001)

# L'enregistrer sur dans un fichier
#config.save("res://Assets/Scenes/Menu/saved_values.cfg")
