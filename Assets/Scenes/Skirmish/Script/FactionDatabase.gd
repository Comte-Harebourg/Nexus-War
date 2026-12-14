class_name FactionDatabase extends Node

@export var Faction_data: Dictionary[String, Faction]

func get_faction_colors(faction: String) -> Array[Color]:
	#Renvoie un tuple des trois couleurs de la faction donnée en paramètre
	if not Faction_data.has(faction):
		print("Faction {faction} non trouvée".format({"faction": faction}))
		return [Color(0,0,0,0),Color(0,0,0,0),Color(0,0,0,0)]
	return [Faction_data[faction].PrimaryColor, Faction_data[faction].SecondaryColor, Faction_data[faction].BackColor]

func get_faction_icon(faction: String) -> Texture2D:
	#Renvoie l'icône de la faction donnée en paramètre
	if not Faction_data.has(faction):
		print("Faction {faction} non trouvée".format({"faction": faction}))
		return 
	return Faction_data[faction].FactionIcon
