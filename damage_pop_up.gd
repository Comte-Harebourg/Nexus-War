class_name DamagePopUp extends Node3D

@export var font: Font = preload("uid://cjr3foxra8cah")
@export var font_size: int = 32
@export var colors: Array[Color] = [Color.WHITE]

func spawn_label(number: int, color_index: int = 0) -> void:
	var new_label := Label3D.new()
	new_label.text = str(number)
	new_label.font = font
	new_label.font_size = font_size
	new_label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	new_label.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
	new_label.modulate = colors[color_index]
	new_label.position = Vector3(randf_range(-0.2, 0.2), randf_range(-0.1, 0.1), 0)
	add_child(new_label)
	var target := new_label.position + Vector3(randf_range(-0.2, 0.2), randf_range(0.4, 0.6), 0)
	var duration := 0.92
	var tween := new_label.create_tween().set_parallel()
	tween.tween_property(new_label, "position", target, duration).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tween.tween_property(new_label, "scale", Vector3.ONE * 1.35, duration).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tween.tween_property(new_label, "modulate:a", 0.0, duration).set_ease(Tween.EASE_IN)
	tween.tween_property(new_label, "outline_modulate:a", 0.0, duration).set_ease(Tween.EASE_IN)
	print("Damage shown at " + str(new_label.position))
	tween.chain().tween_callback(new_label.queue_free)
