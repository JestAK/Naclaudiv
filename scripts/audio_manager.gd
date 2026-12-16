extends Node

const SOUNDS = {
	"click": "res://assets/audio/click.wav",
	"hover": "res://assets/audio/hover.wav",
	"notify": "res://assets/audio/notify.wav",
	"success": "res://assets/audio/success.wav",
	"error": "res://assets/audio/error.wav",
	"blip": "res://assets/audio/blip.wav",
}

const HOVER_SCALE = Vector2(1.04, 1.04)
const PRESS_SCALE = Vector2(0.95, 0.95)
const ANIM_TIME = 0.07

var ui_player: AudioStreamPlayer
var effect_player: AudioStreamPlayer


func _ready() -> void:
	ui_player = AudioStreamPlayer.new()
	effect_player = AudioStreamPlayer.new()
	add_child(ui_player)
	add_child(effect_player)
	get_tree().node_added.connect(_on_node_added)


func play(sound_name: String) -> void:
	var player = effect_player
	if sound_name == "click" or sound_name == "hover":
		player = ui_player
	var path = SOUNDS.get(sound_name, "")
	if path == "" or not ResourceLoader.exists(path):
		return
	player.stream = load(path)
	player.play()


func _on_node_added(node: Node) -> void:
	if node is BaseButton:
		node.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
		node.mouse_entered.connect(_on_button_hover.bind(node))
		node.mouse_exited.connect(_on_button_exit.bind(node))
		node.button_down.connect(_on_button_down.bind(node))
		node.button_up.connect(_on_button_up.bind(node))
		node.pressed.connect(play.bind("click"))


func _can_scale(button: BaseButton) -> bool:
	if button.has_meta("no_scale"):
		return false
	return not (button is OptionButton or button is CheckButton)


func _animate_scale(button: BaseButton, target: Vector2) -> void:
	if not _can_scale(button):
		return
	button.pivot_offset = button.size * 0.5
	var tween = button.create_tween()
	tween.tween_property(button, "scale", target, ANIM_TIME)


func _on_button_hover(button: BaseButton) -> void:
	if button.disabled:
		return
	button.modulate = Color(1.1, 1.1, 1.1)
	_animate_scale(button, HOVER_SCALE)
	play("hover")


func _on_button_exit(button: BaseButton) -> void:
	button.modulate = Color.WHITE
	_animate_scale(button, Vector2.ONE)


func _on_button_down(button: BaseButton) -> void:
	if button.disabled:
		return
	_animate_scale(button, PRESS_SCALE)


func _on_button_up(button: BaseButton) -> void:
	if button.disabled:
		_animate_scale(button, Vector2.ONE)
		return
	var target = HOVER_SCALE if button.is_hovered() else Vector2.ONE
	_animate_scale(button, target)
