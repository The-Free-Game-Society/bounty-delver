@tool
class_name SkillTree
extends Node2D

@export var edge_width: float = 3.0
@export var edge_dash: float = 2.0
@export var edge_color: Color = Color.WHITE
@export_tool_button("Update", "3D") var update_button: Callable = queue_redraw

var upgrades_levels: Dictionary[StringName, int] = {}


func _ready() -> void:
	if not Engine.is_editor_hint():
		Editor.started_building.connect(update)
		GlobalRefs.skill_tree = self
		for node in get_children():
			if node is SkillNode:
				node.purchased.connect(update)


func _draw() -> void:
	for node in get_children():
		if node is SkillNode and node.visible:
			if node.dependent_from:
				draw_dashed_edge(node, node.dependent_from)


func update() -> void:
	for node in get_children():
		if node is SkillNode:
			node.update()
	queue_redraw()


func draw_dashed_edge(node_a, node_b) -> void:
	draw_dashed_line(node_a.position, node_b.position, edge_color, edge_width, edge_dash)


func set_skill(skill_name: StringName, level: int) -> void:
	upgrades_levels[skill_name] = level
	var node: SkillNode = get_node_or_null(NodePath(skill_name))
	if node:
		node.level = level
		node.update()


func try_spend_money(amount: int = 0) -> bool:
	if PersistentData.money >= amount:
		PersistentData.money -= amount
		SignalBus.buy_succeeded.emit()
		return true
	else:
		SignalBus.buy_failed.emit()
		return false
