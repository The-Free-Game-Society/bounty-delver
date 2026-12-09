class_name SkillNode
extends Node2D

signal purchased

enum UpgradeType {
	NUMBER,
	PERCENTAGE,
}

@export var unlocked_texture: Texture2D
@export var locked_texture: Texture2D
@export var maxed_texture: Texture2D
@export var dependent_from: SkillNode = null
@export var show_rate: bool = true
@export var tooltip: UpgradeTooltip = null
@export var max_level: int = 1
@export var upgrade_type: UpgradeType = UpgradeType.NUMBER
@export var upgrade_variable: String = ""
@export var rate: int = 0
@export_multiline var title: String = "Title"
@export_multiline var description: String = "Description"
@export var constant_price: int = 0
@export var price: Array[int] = []

var level: int = 0

@onready var button: UIButton = $UIButton
@onready var sprite: Sprite2D = $Sprite2D
@onready var cursor: AnimatedSprite2D = $AnimatedSprite2D
@onready var _skill_tree: SkillTree = get_parent()


func _ready() -> void:
	tooltip.hide()
	cursor.hide()
	button.mouse_entered.connect(_on_mouse_entered)
	button.mouse_exited.connect(_on_mouse_exited)
	button.pressed.connect(_on_pressed)
	price.resize(max_level + 1)
	tooltip.title = title
	update()


func _on_mouse_entered() -> void:
	Audio.sound.select.play()
	tooltip.show()
	cursor.show()


func _on_mouse_exited() -> void:
	tooltip.hide()
	cursor.hide()


func _on_pressed() -> void:
	if level < max_level and not is_locked() and _skill_tree.try_spend_money(get_price()):
		level += 1
		# WARNING this won't work anymore
		#if upgrade_variable and upgrade_variable in G:
			#G.set(upgrade_variable, G.get(upgrade_variable) + rate)
		#_skill_tree.upgrades_levels[name] = level
		purchased.emit()


func update() -> void:
	visible = not is_locked() or has_purchased_parent()
	update_sprite()
	update_tooltip()


func update_sprite() -> void:
	if level == max_level:
		sprite.texture = maxed_texture
	elif PersistentData.money >= get_price() and not is_locked():
		sprite.texture = unlocked_texture
	else:
		sprite.texture = locked_texture


func update_tooltip() -> void:
	tooltip.description = build_description()
	tooltip.price = get_price()
	if level == max_level:
		tooltip.show_maxed = true
	tooltip.update()


func is_locked() -> bool:
	return dependent_from and dependent_from.level == 0


func has_purchased_parent() -> bool:
	return dependent_from != null and dependent_from.level > 0


func get_price() -> int:
	var p: int = constant_price
	if constant_price == 0:
		p = price[level]
	return p


func build_description() -> String:
	var text: String = description
	if upgrade_variable.is_empty():
		return text
	# WARNING this won't work anymore

	#if not upgrade_variable in G:
		#return text
#
	#var current_value: int = G.get(upgrade_variable)
	#var future_value: int = current_value + rate
#
	#var current_value_text: String = format_upgrade_value(current_value)
	#var rate_value_text: String = format_upgrade_value(rate, true)
	#var future_value_text: String = format_upgrade_value(future_value)
#
	#text = text.replace("{rate}", rate_value_text)
#
	#if show_rate:
		#if level == max_level:
			#text += "\nCurrent: " + current_value_text
		#else:
			#text += "\n" + current_value_text + " → " + future_value_text
#
	#return text
	return ""


func format_upgrade_value(value: int, plus: bool = false) -> String:
	var s: String = str(value)
	if plus and value > 0:
		s = "+" + s
	match upgrade_type:
		UpgradeType.PERCENTAGE:
			return "[color=" + "5ab552" + "]" + s + "%" + "[/color]"
		_:
			return "[color=" + "5ab552" + "]" + s + "[/color]"
