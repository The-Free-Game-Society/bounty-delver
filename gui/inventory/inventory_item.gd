class_name InventoryItem
extends DragButton

@export var id: StringName = ""
@export var amount: int = 1
@onready var _icon: TextureRect = $TextureRect
@onready var _amount: Label = $MarginContainer/Label
var _has_icon: bool = false
signal selected(item: InventoryItem)

func _ready() -> void:
	super()
	pressed.connect(_on_selected)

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
