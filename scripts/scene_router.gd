extends Node

const SCENES = {
	"menu": "res://scenes/main_menu/main_menu.tscn",
	"settings": "res://scenes/settings/settings.tscn",
	"credits": "res://scenes/credits/credits.tscn",
	"room": "res://scenes/room/room.tscn",
	"work": "res://scenes/work/work.tscn",
	"summary": "res://scenes/day_summary/day_summary.tscn",
	"final": "res://scenes/final/final.tscn",
}

const FADE_TIME = 0.15

var fade: ColorRect
var busy = false


func _ready() -> void:
	var layer = CanvasLayer.new()
	layer.layer = 100
	add_child(layer)
	fade = ColorRect.new()
	fade.color = Color.BLACK
	fade.modulate.a = 0.0
	fade.mouse_filter = Control.MOUSE_FILTER_IGNORE
	fade.set_anchors_preset(Control.PRESET_FULL_RECT)
	layer.add_child(fade)


func go_to(scene_name: String) -> void:
	if busy:
		return
	busy = true
	fade.mouse_filter = Control.MOUSE_FILTER_STOP
	var tween = create_tween()
	tween.tween_property(fade, "modulate:a", 1.0, FADE_TIME)
	await tween.finished
	get_tree().change_scene_to_file(SCENES[scene_name])
	tween = create_tween()
	tween.tween_property(fade, "modulate:a", 0.0, FADE_TIME)
	await tween.finished
	fade.mouse_filter = Control.MOUSE_FILTER_IGNORE
	busy = false


func continue_game() -> void:
	if GameState.get_final() != "":
		go_to("final")
	elif GameState.day_closed:
		go_to("summary")
	else:
		go_to("room")
