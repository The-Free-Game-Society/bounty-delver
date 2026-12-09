class_name MapCamera2D
extends Camera2D

@export_range(0.1, 10.0) var zoom_factor: float = 1.25
@export_range(0.01, 100.0) var zoom_min: float = 0.1
@export_range(0.01, 100.0) var zoom_max: float = 10.0
@export var zoom_relative: bool = true
@export var zoom_keyboard: bool = true
@export_range(0.0, 10_000.0) var pan_speed: float = 400.0
@export var pan_keyboard: bool = true
@export_category("Anchor borders")
@export var anchor: Node2D = null
@export var anchor_limit_width: bool = true
@export var anchor_limit_height: bool = true
@export var left_border: float = 0.0
@export var top_border: float = 0.0
@export var right_border: float = 0.0
@export var bottom_border: float = 0.0
@export_category("Global limits")
@export var global_limit_width: bool = false
@export var global_limit_height: bool = false

var _target_pos: Vector2 = Vector2.ZERO
var _target_zoom: Vector2 = Vector2.ZERO
var _base_zoom: Vector2 = Vector2.ZERO
var _anchor_offset: Vector2 = Vector2.ZERO
var _is_dragging: bool = false
var _viewport_size: Vector2 = Vector2.ONE
var fist_move: bool = false


func _ready() -> void:
	# HACK
	if get_parent().name == "skill_tree":
		GlobalRefs.skill_tree_camera = self
	else:
		GlobalRefs.level_camera = self
	_viewport_size = get_viewport_rect().size
	_base_zoom = zoom
	_target_zoom = zoom
	_target_pos = global_position
	if anchor:
		_anchor_offset = anchor.global_position - global_position


func _process(delta: float) -> void:
	if not enabled:
		return
	if pan_keyboard:
		var pan_dir: Vector2 = Vector2.ZERO
		if Input.is_action_pressed("left") or Input.is_key_pressed(KEY_LEFT):
			pan_dir.x -= 1.0
		if Input.is_action_pressed("right") or Input.is_key_pressed(KEY_RIGHT):
			pan_dir.x += 1.0
		if Input.is_action_pressed("up") or Input.is_key_pressed(KEY_UP):
			pan_dir.y -= 1.0
		if Input.is_action_pressed("down") or Input.is_key_pressed(KEY_DOWN):
			pan_dir.y += 1.0
		if not fist_move and pan_dir != Vector2.ZERO:
			SignalBus.level_camera_moved_first_time.emit()
			fist_move = true
		_target_pos += pan_dir * pan_speed * delta / zoom

	var vp_half: Vector2 = _viewport_size / _target_zoom / 2.0
	if anchor:
		var anchor_world: Vector2 = anchor.global_position - _anchor_offset
		var pan_range: Vector2 = (_viewport_size / _base_zoom - _viewport_size / _target_zoom) / 2.0
		pan_range = pan_range.max(Vector2.ZERO)

		if anchor_limit_width:
			_target_pos.x = clamp(
				_target_pos.x,
				anchor_world.x - pan_range.x - left_border,
				anchor_world.x + pan_range.x + right_border,
			)
		if anchor_limit_height:
			_target_pos.y = clamp(
				_target_pos.y,
				anchor_world.y - pan_range.y - top_border,
				anchor_world.y + pan_range.y + bottom_border,
			)

	if global_limit_width:
		_target_pos.x = clamp(_target_pos.x, limit_left + vp_half.x, limit_right - vp_half.x)
	if global_limit_height:
		_target_pos.y = clamp(_target_pos.y, limit_top + vp_half.y, limit_bottom - vp_half.y)

	zoom = _target_zoom
	global_position = _target_pos


func _input(event: InputEvent) -> void:
	if not enabled:
		return
	if event is InputEventMouseButton:
		if event.button_index == MOUSE_BUTTON_MIDDLE:
			_is_dragging = event.pressed
			if not fist_move:
				SignalBus.level_camera_moved_first_time.emit()
				fist_move = true
	elif event is InputEventMouseMotion and _is_dragging:
		_target_pos -= (event as InputEventMouseMotion).relative / zoom
	elif event is InputEventKey:
		_handle_key(event)


func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseButton:
		match event.button_index:
			MOUSE_BUTTON_WHEEL_UP:
				_apply_zoom(zoom_factor)
			MOUSE_BUTTON_WHEEL_DOWN:
				_apply_zoom(1.0 / zoom_factor)


func _handle_key(event: InputEventKey) -> void:
	if event.echo:
		return

	if zoom_keyboard and event.pressed:
		match event.keycode:
			KEY_EQUAL:
				_apply_zoom(zoom_factor if zoom_factor > 1.0 else 1.0 / zoom_factor)
			KEY_MINUS:
				_apply_zoom(zoom_factor if zoom_factor < 1.0 else 1.0 / zoom_factor)


func _apply_zoom(factor: float) -> void:
	var new_zoom: Vector2 = (_target_zoom * factor).clamp(Vector2.ONE * zoom_min, Vector2.ONE * zoom_max)
	if zoom_relative:
		_target_pos += (get_global_mouse_position() - global_position) * (Vector2.ONE - zoom / new_zoom)
	_target_zoom = new_zoom
