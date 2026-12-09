class_name Report

var items: Array[ReportItem]


func add_item(ore: Ore, amount: int, value: int) -> void:
	items.append(ReportItem.new(ore, amount, value))


class ReportItem:
	var icon: Texture2D
	var amount: int
	var title: String
	var value: int

	func _init(ore: Ore, _amount: int, _value: int):
		icon = ore.resource_texture
		amount = _amount
		title = ore.name
		value = _value
