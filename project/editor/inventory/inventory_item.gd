class_name InventoryItem
extends DragButton

signal selected(item: InventoryItem)

var item: Item
var amount: int = 1
var _has_icon: bool = false

@onready var _icon: TextureRect = $TextureRect
@onready var _amount: Label = $MarginContainer/Label


func _ready() -> void:
	super()
	pressed.connect(_on_selected)


func init(p_item: Item, p_amount: int):
	item = p_item
	set_amount(p_amount)
	set_icon(item.texture)
	tooltip_text = item.tooltip


func _on_selected() -> void:
	selected.emit(self)


func set_icon(new_icon: Texture2D) -> void:
	if new_icon:
		_icon.texture = new_icon
		_has_icon = true


func set_amount(new_amount: int) -> void:
	if new_amount <= 1:
		_amount.text = ""
	else:
		_amount.text = "x" + str(new_amount)
