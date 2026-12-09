class_name ReportWindow
extends VBoxContainer

@export var parent_container: Control = self
@export var total_value_label: Label = null

var total_value: int = 0


func _ready() -> void:
	visibility_changed.connect(_on_visibility_changed)
	Editor.show_in(parent_container, [Editor.Mode.REPORTING])


func _update():
	_clear()
	if PersistentData.report:
		for item in PersistentData.report.items:
			_add_item(item)


func _clear() -> void:
	total_value = 0
	total_value_label.text = Utils.compact(total_value)
	total_value_label.tooltip_text = str(total_value)
	for i in get_children():
		i.queue_free()


func _add_item(report_item: Report.ReportItem) -> void:
	var window_item: ReportWindowItem = SceneLibrary.report_item.instantiate()
	add_child(window_item)
	window_item.init(report_item)

	total_value += report_item.value
	total_value_label.text = Utils.compact(total_value)
	total_value_label.tooltip_text = str(total_value)


func _on_visibility_changed():
	if visible:
		_update()
