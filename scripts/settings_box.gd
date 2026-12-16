extends VBoxContainer
# Music / Effects sliders and a mute toggle. Used by the main menu and pause menu.

const UiKit := preload("res://scripts/ui_kit.gd")

var mute_check: CheckButton

func _ready() -> void:
	add_theme_constant_override("separation", 8)
	add_child(_row("Music", Save.music_vol, Sfx.set_music_volume))
	add_child(_row("Effects", Save.sfx_vol, Sfx.set_sfx_volume))
	mute_check = CheckButton.new()
	mute_check.text = "Mute (M)"
	mute_check.button_pressed = Save.muted
	mute_check.add_theme_font_size_override("font_size", 20)
	mute_check.toggled.connect(Sfx.set_muted)
	add_child(mute_check)
	Sfx.mute_changed.connect(_on_mute_changed)

func _on_mute_changed(on: bool) -> void:
	mute_check.set_pressed_no_signal(on)

func _row(title: String, value: float, setter: Callable) -> HBoxContainer:
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 12)
	var label := UiKit.make_label(title, 20)
	label.custom_minimum_size = Vector2(90, 0)
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	row.add_child(label)
	var slider := HSlider.new()
	slider.min_value = 0.0
	slider.max_value = 1.0
	slider.step = 0.05
	slider.value = value
	slider.custom_minimum_size = Vector2(240, 28)
	slider.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	slider.value_changed.connect(setter)
	row.add_child(slider)
	return row
