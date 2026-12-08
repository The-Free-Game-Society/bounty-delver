extends Sprite2D


func _ready() -> void:
	Editor.started_building.connect(appear)
	Editor.finished_building.connect(disappear)


func _process(_delta: float) -> void:
	global_position.x = Editor.current_grid.global_position.x + 485


func appear() -> void:
	Tweens.create_simple(self, "global_position:y", 303, 1, 6, 1)


func disappear() -> void:
	Tweens.create_simple(self, "global_position:y", -303, 2, 2, 1)
