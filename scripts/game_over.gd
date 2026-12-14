extends CanvasLayer

@onready var label: Label = $CenterContainer/VBoxContainer/Label
@onready var button: Button = $CenterContainer/VBoxContainer/Button

func _ready() -> void:
	hide()
	button.pressed.connect(_on_play_again)

func show_result(title: String, radius: float) -> void:
	label.text = "%s\nFinal size: %d" % [title, radius]
	show()
	get_tree().paused = true
	button.grab_focus()

func _on_play_again() -> void:
	get_tree().paused = false
	get_tree().reload_current_scene()
