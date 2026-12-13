@tool
class_name Spawner extends Sprite3D

@export var id: String #Id de l'unité à spwan

func _ready() -> void:
	#Pour éviter qu'il soit visible en jeu, lorque l'on ajoutera un sprite
	if Engine.is_editor_hint(): visible = true
	else: visible = false

func _process(delta: float) -> void:
	#Snap le spawner avec les grilles, à cause de l'offset j'ai pas pu faire mieux
	position = position.snapped(Vector3(3.125,0,3.125))
