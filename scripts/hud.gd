extends CanvasLayer

@onready var player = $"../PlayerBlob"
@onready var spawner = $"../Spawner"
@onready var label: Label = $VBoxContainer/Label
@onready var bar: ProgressBar = $VBoxContainer/ProgressBar

func _ready() -> void:
	bar.min_value = player.size
	bar.max_value = spawner.WIN_SIZE

func _process(_delta: float) -> void:
	label.text = "Size: %.1f" % player.size
	bar.value = player.size
