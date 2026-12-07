extends Control

@onready var status_label: Label = $CenterBox/StatusLabel


func _ready() -> void:
	if status_label != null:
		status_label.text = "Chặng G0 đã sẵn sàng — Godot 4.7.2 + MCP Toolkit"
