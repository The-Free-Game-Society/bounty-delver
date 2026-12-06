class_name Report
extends VBoxContainer

const ITEM_SCENE: PackedScene = preload("res://gui/report/report_item.tscn")

@export var parent_container: Control = self
@export var total_value_label: Label = null

var total_value: int = 0


func _ready() -> void:
	G.report = self
	Editor.show_in(parent_container, [Editor.Mode.REPORTING])
	clear()


func clear() -> void:
	total_value = 0
	total_value_label.text = G.compact(total_value)
	total_value_label.tooltip_text = str(total_value)
	for i in get_children():
		i.queue_free()


func add_item(id: StringName, amount: int, value: int) -> void:
	var new_item: ReportItem = ITEM_SCENE.instantiate()
	new_item.icon = G.RESOURCE_TEXTURE[id]
	new_item.amount = amount
	new_item.title = id
	new_item.value = value
	total_value += value
	total_value_label.text = G.compact(total_value)
	total_value_label.tooltip_text = str(total_value)
	add_child(new_item)
