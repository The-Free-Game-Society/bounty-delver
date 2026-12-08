extends Node

const GLOW_EXEMPT_GROUP: StringName = &"glow_exempt"
const GLOW_FORCED_GROUP: StringName = &"glow_forced" # TODO
const THRESHOLD_MARGIN: float = 2.0 / 255.0
const ORIGINAL_SELF_MODULATE_META: StringName = &"_glow_controller_original_self_modulate"
const BASE_BRIGHTNESS_META: StringName = &"_glow_controller_base_brightness"

var _environment: Environment = null
var _darken_factor: float = 1.0
var _canvas_max_layer: int = 0
var _base_brightness: float = 1.0


func _ready() -> void:
	get_tree().node_added.connect(_on_node_added)
	get_tree().scene_changed.connect(_setup)
	_setup.call_deferred()


func _on_node_added(node: Node) -> void:
	if node is WorldEnvironment:
		_setup.call_deferred()
	if not (node is CanvasItem) or _environment == null:
		return

	var exempt: bool = false
	var layer: int = 0
	var has_layer: bool = false
	var ancestor: Node = node
	while ancestor != null:
		if ancestor.is_in_group(GLOW_EXEMPT_GROUP):
			exempt = true
		if not has_layer and ancestor is CanvasLayer:
			layer = (ancestor as CanvasLayer).layer
			has_layer = true
		ancestor = ancestor.get_parent()

	_apply_item(node as CanvasItem, exempt, layer)


func _setup() -> void:
	var world_environments: Array[Node] = get_tree().root.find_children("*", "WorldEnvironment", true, false)
	var world_environment: WorldEnvironment = null
	for node in world_environments:
		var candidate: WorldEnvironment = node as WorldEnvironment
		if candidate.get_viewport() != get_tree().root:
			continue
		if world_environment != null:
			push_error("GlowController: more than one WorldEnvironment is assigned to the main viewport.")
			return
		world_environment = candidate
	if world_environment == null:
		push_error("GlowController: WorldEnvironment was not found in the main viewport.")
		return
	if world_environment.environment == null:
		push_error("GlowController: WorldEnvironment has no Environment resource.")
		return

	var environment: Environment = world_environment.environment
	if not environment.glow_enabled:
		push_error("GlowController: enable Glow in WorldEnvironment.")
		return
	if environment.background_mode != Environment.BG_CANVAS:
		push_error("GlowController: WorldEnvironment Background Mode must be Canvas for 2D Glow.")
		return
	if not is_zero_approx(environment.glow_bloom):
		push_error("GlowController: Glow Bloom must be 0; Bloom makes pixels below HDR Threshold glow too.")
		return

	var threshold: float = clampf(environment.glow_hdr_threshold, 0.0, 1.0)
	var darken_factor: float = threshold - THRESHOLD_MARGIN
	if darken_factor <= 0.0:
		push_error("GlowController: HDR Threshold is too low for the configured threshold margin.")
		return
	if not environment.adjustment_enabled and (
		not is_equal_approx(environment.adjustment_contrast, 1.0)
		or not is_equal_approx(environment.adjustment_saturation, 1.0)
		or environment.adjustment_color_correction != null
	):
		push_error("GlowController: enable Environment Adjustments manually because other adjustment values are already configured.")
		return

	if _environment != environment:
		_environment = environment
		if not environment.has_meta(BASE_BRIGHTNESS_META):
			var base_brightness: float = environment.adjustment_brightness
			if not environment.adjustment_enabled:
				base_brightness = 1.0
			environment.set_meta(BASE_BRIGHTNESS_META, base_brightness)
		_base_brightness = float(environment.get_meta(BASE_BRIGHTNESS_META))

	_darken_factor = darken_factor
	_canvas_max_layer = environment.background_canvas_max_layer
	environment.adjustment_enabled = true
	environment.adjustment_brightness = _base_brightness / _darken_factor

	if _darken_factor < 0.9:
		push_warning("GlowController: low HDR Threshold requires strong brightness compensation; glow_exempt objects will also become brighter.")

	_apply_tree(get_tree().root, false, 0)


func _apply_tree(node: Node, inherited_exempt: bool, inherited_layer: int) -> void:
	var exempt: bool = inherited_exempt or node.is_in_group(GLOW_EXEMPT_GROUP)
	var layer: int = inherited_layer
	if node is CanvasLayer:
		layer = (node as CanvasLayer).layer
	if node is CanvasItem:
		_apply_item(node as CanvasItem, exempt, layer)
	for child in node.get_children(true):
		_apply_tree(child, exempt, layer)


func _apply_item(item: CanvasItem, exempt: bool, layer: int) -> void:
	var original: Color
	if exempt or layer > _canvas_max_layer or item.get_viewport() != get_tree().root:
		if item.has_meta(ORIGINAL_SELF_MODULATE_META):
			original = item.get_meta(ORIGINAL_SELF_MODULATE_META)
			item.self_modulate = original
			item.remove_meta(ORIGINAL_SELF_MODULATE_META)
		return

	if not item.has_meta(ORIGINAL_SELF_MODULATE_META):
		item.set_meta(ORIGINAL_SELF_MODULATE_META, item.self_modulate)
	original = item.get_meta(ORIGINAL_SELF_MODULATE_META)
	item.self_modulate = Color(
		original.r * _darken_factor,
		original.g * _darken_factor,
		original.b * _darken_factor,
		original.a
	)
