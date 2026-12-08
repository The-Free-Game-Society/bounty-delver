class_name UpgradeTooltip
extends PanelContainer

@export_multiline var title: String
@export_multiline var description: String
@export var price: int = 123
@export var hide_price: bool = false
@export var show_maxed: bool = false

@onready var title_label: Label = %Title
@onready var desc_label: RichTextLabel = %Description
@onready var price_container: HBoxContainer = %PriceContainer
@onready var price_label: Label = %Price
@onready var maxed_label: Label = %Maxed


func _ready() -> void:
	update()


func update() -> void:
	title_label.text = title
	desc_label.text = description
	price_container.visible = not hide_price and price > 0 and not show_maxed
	price_label.text = str(price)
	maxed_label.visible = show_maxed
