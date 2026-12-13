extends Node2D

func _on_normal_pressed() -> void:
	%ColorRect.modulate.a = 0.0
	var tween = create_tween()
	tween.tween_property($ColorRect,"modulate:a", 1.0, 0.5)
	await tween.finished
	get_tree().change_scene_to_file("res://Normal.tscn")


func _on_ante_pressed() -> void:
	var tween = create_tween()
	tween.tween_property($ColorRect,"modulate:a", 1.0, 0.5)
	await tween.finished
	get_tree().change_scene_to_file("res://game.tscn")
