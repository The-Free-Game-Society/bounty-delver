extends ProgressBar

@export var parent_container: Control = self
@export var target: Node = null
@export var max_value_var: StringName = ""
@export var current_value_var: StringName = ""

@onready var label: Label = $Label


func _ready() -> void:
	assert(target)
	assert(max_value_var in target)
	assert(current_value_var in target)
	Editor.show_in(parent_container, [Editor.Mode.RUNNING])


func _physics_process(_delta: float) -> void:
	var max_val: float = target.get(max_value_var)
	var val: float = target.get(current_value_var)
	max_value = max_val
	value = val
	label.text = Utils.compact(int(val)) + "/" + Utils.compact(int(max_val))
	parent_container.tooltip_text = label.text
