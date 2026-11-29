extends CanvasLayer

@onready var ui_displayed: bool = false
@onready var faction_icon: TextureRect = %FactionIcon
@onready var turn_number: Label = %TurnNumber
@onready var faction_data: FactionDatabase = %FactionData
@onready var action_ui: VBoxContainer = %ActionUI
@onready var wait_button: Button = %Wait
@onready var end_turn_button: Button = %EndTurn
@onready var action_buttons: Array[Button] = [%Action1, %Action2, %Action3]
@onready var grid: GridManager = %Grid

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
	grid.unselect_tile()
