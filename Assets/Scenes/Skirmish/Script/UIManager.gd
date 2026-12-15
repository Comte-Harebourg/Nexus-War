extends CanvasLayer

@onready var ui_displayed: bool = false
@onready var faction_icon: TextureRect = %FactionIcon
@onready var turn_number: Label = %TurnNumber
@onready var faction_data: FactionDatabase = %FactionData
@onready var faction_ui: NinePatchRect = %FactionUI
@onready var action_ui: VBoxContainer = %ActionUI
@onready var wait_button: Button = %Wait
@onready var end_turn_button: Button = %EndTurn
@onready var action_buttons: Array[Button] = [%Action1, %Action2, %Action3]
@onready var grid: GridManager = %Grid
@onready var tile_ui: NinePatchRect = %TileUI
@onready var tile_label: Label = %TileLabel
@onready var cover_list: Array[TextureRect] = [%CoverIcon1, %CoverIcon2, %CoverIcon3, %CoverIcon4, %CoverIcon5]
@onready var tile_data: TileDatabase = %TileData
@export var positive_cover_colors: Array[Color] = [Color(0.467, 0.467, 1.0, 1.0), Color(0.337, 0.337, 1.0, 1.0)]
@export var negative_cover_colors: Array[Color] = [Color(1.0, 0.467, 0.467, 1.0), Color(1.0, 0.337, 0.337, 1.0)]
@onready var turn_animation: TextureRect = %TurnAnimationSrite
@onready var turn_animation_label: Label = %TurnAnimationLabel

func update_faction_ui(turn: int, faction: String) -> void:
	#Mets à jour l'UI de Faction avec le nombre de tour et l'icone de faction
	turn_number.text="TOUR "+str(turn)+"\n"+faction.to_upper()
	faction_icon.texture=faction_data.get_faction_icon(faction)

func show_action_ui(unit: Unit = null) -> void:
	#Déplace le menu d'action à l'empalcement de la souris et le met à jour en fonction de l'unité
	ui_displayed = true
	action_ui.position=get_viewport().get_mouse_position()
	action_ui.visible = true
	if unit:
		wait_button.visible = true
		for i in range(min(unit.capacitie.size(),3)):
			action_buttons[i].text = unit.capacitie[i].capacity_name
			action_buttons[i].visible = true

func hide_action_ui() -> void:
	#Cache le menu d'action
	action_ui.visible = false
	wait_button.visible = false
	for button in action_buttons: button.visible = false
	ui_displayed = false

func show_tile_ui(tile: String) -> void:
	#Affiche l'ui de tuile en fonction d'une tuile fournie
	var cover = tile_data.get_tile(tile).cover
	var colors: Array[Color] = positive_cover_colors if cover >= 0 else negative_cover_colors
	if cover: for i in range(cover_list.size()):
			if i < abs(cover): cover_list[i].material.set_shader_parameter("output_palette_array", colors)
			else: cover_list[i].material.set_shader_parameter("output_palette_array", cover_list[i].material.get_shader_parameter("input_palette_array"))
	tile_label.text = tile.to_upper()
	tile_ui.visible = true

func hide_tile_ui() -> void:
	#Cache l'ui des tuiles
	tile_ui.visible = false

func change_ui_colors(faction: String) -> void:
	#Change al couleur de l'ui pour s'accorder à une faction donnée en paramètre
	faction_ui.material.set_shader_parameter("output_palette_array", [faction_data.get_faction_colors(faction)[2],faction_data.get_faction_colors(faction)[1]])
	tile_ui.material.set_shader_parameter("output_palette_array", [faction_data.get_faction_colors(faction)[2],faction_data.get_faction_colors(faction)[1]])
	turn_animation.material.set_shader_parameter("output_palette_array", [faction_data.get_faction_colors(faction)[0],faction_data.get_faction_colors(faction)[1]])

func play_turn_animation(turn: int) -> void:
	#Joue l'animation du changement de tour
	turn_animation_label.text = "TOUR " + str(turn)
	turn_animation.visible = true
	turn_animation.position = Vector2(-1152.0, 260)
	var tween: Tween = get_tree().create_tween().set_trans(Tween.TRANS_CIRC).set_ease(Tween.EASE_OUT_IN)
	await tween.tween_property(turn_animation, "position", Vector2(1152.0, 260), 1.68).finished
	turn_animation.visible = false
	
	
