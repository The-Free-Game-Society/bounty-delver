class_name ReportItem
extends HBoxContainer

@export var icon: Texture2D = null
@export var amount: int = 123
@export var title: String = "Titanium"
@export var value: int = 123

@onready var icon_sprite: TextureRect = %Icon
@onready var amount_label: Label = %Amount
@onready var title_label: Label = %Title
@onready var value_label: Label = %Value


func _ready() -> void:
	_update()


func _update() -> void:
	icon_sprite.texture = icon
	amount_label.text = "x" + G.compact(amount)
	amount_label.tooltip_text = str(amount)
	title_label.text = title
	value_label.text = G.compact(value)
	value_label.tooltip_text = str(value)
