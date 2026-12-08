extends Node

var _active_nodes: Dictionary[Node, Tween]
var _active_tweens: Dictionary[Tween, Node]
var _tween_property: Dictionary[Tween, StringName]
var _tween_value: Dictionary[Tween, Variant]


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS


func create_simple(
	node: Node,
	property: StringName,
	final_val: Variant,
	duration: float,
	trans: int = 10,
	easing: int = 1,
	delay: float = 0,
) -> Tween:
	if not node: # or not node.get(property):
		return
	if node in _active_nodes:
		var old_tween: Tween = _active_nodes[node]
		_active_nodes.erase(node)
		node.set_indexed(NodePath(_tween_property[old_tween]), _tween_value[old_tween])
		_active_tweens.erase(old_tween)
		_tween_property.erase(old_tween)
		_tween_value.erase(old_tween)
		old_tween.finished.emit()
		old_tween.kill()
	var new_tween: Tween = node.create_tween()
	_active_tweens[new_tween] = node
	_active_nodes[node] = new_tween
	_tween_property[new_tween] = property
	_tween_value[new_tween] = final_val
	new_tween.tween_property(
		node,
		NodePath(property),
		final_val,
		duration,
	).set_trans(trans).set_ease(easing).set_delay(delay)
	new_tween.finished.connect(_clean.bind(node, new_tween))
	if not node.is_connected("tree_exiting", _clean_node):
		node.tree_exiting.connect(_clean_node.bind(node))
	return new_tween


func create_backing(
	node: Node,
	property: StringName,
	final_val: Variant,
	duration1: float,
	duration2: float,
	trans: int = 10,
	easing: int = 1,
	del: float = 0,
) -> Tween:
	if not node: # or not node.get(property):
		return
	if node in _active_nodes:
		var old_tween: Tween = _active_nodes[node]
		_active_nodes.erase(node)
		node.set_indexed(NodePath(_tween_property[old_tween]), _tween_value[old_tween])
		_active_tweens.erase(old_tween)
		_tween_property.erase(old_tween)
		_tween_value.erase(old_tween)
		old_tween.finished.emit()
		old_tween.kill()
	var original_val: Variant = node.get_indexed(NodePath(property))
	var target_val: Variant = final_val
	if final_val is Callable:
		target_val = final_val.call(original_val)
	var new_tween: Tween = node.create_tween()
	_active_tweens[new_tween] = node
	_active_nodes[node] = new_tween
	_tween_property[new_tween] = property
	_tween_value[new_tween] = original_val
	new_tween.tween_property(
		node,
		NodePath(property),
		target_val,
		duration1,
	).set_trans(trans).set_ease(easing)
	new_tween.tween_property(
		node,
		NodePath(property),
		original_val,
		duration2,
	).set_trans(trans).set_ease(easing).set_delay(del)
	new_tween.finished.connect(_clean.bind(node, new_tween))
	if not node.is_connected("tree_exiting", _clean_node):
		node.tree_exiting.connect(_clean_node.bind(node))
	return new_tween


# tree_exiting is only ever connected once per node, so its bound tween would go stale;
# look the current one up instead
func _clean_node(node: Node) -> void:
	if node not in _active_nodes:
		return
	_clean(node, _active_nodes[node])


func _clean(node: Node, tween: Tween) -> void:
	_active_nodes.erase(node)
	_active_tweens.erase(tween)
	_tween_property.erase(tween)
	_tween_value.erase(tween)
