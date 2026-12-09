class_name ReportWindowItem
extends HBoxContainer

var item: Report.ReportItem

@onready var icon_sprite: TextureRect = %Icon
@onready var amount_label: Label = %Amount
@onready var title_label: Label = %Title
@onready var value_label: Label = %Value


func init(_item: Report.ReportItem):
	item = _item
	_update()


func _update() -> void:
	icon_sprite.texture = item.icon
	amount_label.text = "x" + Utils.compact(item.amount)
	amount_label.tooltip_text = str(item.amount)
	title_label.text = item.title
	value_label.text = Utils.compact(item.value)
	value_label.tooltip_text = str(item.value)
