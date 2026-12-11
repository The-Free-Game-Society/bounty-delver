class_name Wheel
extends Part

@export var spinning_part: Sprite2D = null
@export var wheel_radius: float = 16
@export var arrow1: Sprite2D = null
@export var arrow2: Sprite2D = null
@export var raycast: Area2D = null

@export var mirror: bool = false:
	set(v):
		if v != mirror:
			mirror = v
			if mirror:
				_spin_dir = -1
				arrow1.hide()
				arrow2.show()
			else:
				arrow1.show()
				arrow2.hide()
				_spin_dir = 1
			if is_spinning:
				_remove_drive()
				_apply_drive()

@export var velocity: Vector2 = Vector2(200, 0):
	set(v):
		if v != velocity:
			if is_spinning:
				_remove_drive()
				velocity = v
				_apply_drive()
			velocity = v

var _spin_dir: int = 1
var touching_map: bool = false

var is_spinning: bool = false:
	set(v):
		if v != is_spinning:
			if v:
				if _drain_fuel(true, get_physics_process_delta_time()):
					_apply_drive()
			else:
				_remove_drive()
			is_spinning = v

var _drive_velocity: Vector2 = Vector2.ZERO


func _ready() -> void:
	super()
	arrow1.show()
	arrow2.hide()
	raycast.body_entered.connect(_on_map_touched)
	raycast.body_exited.connect(_on_map_untouched)


var prev_pos: Vector2 = Vector2.ZERO


func _physics_process(delta: float) -> void:
	if toggled and touching_map:
		var angular_velocity = vehicle.velocity / wheel_radius
		spinning_part.rotation = wrapf(
			spinning_part.rotation + angular_velocity.length() * delta * _spin_dir,
			0,
			TAU,
		)
		if not prev_pos.is_equal_approx(global_position):
			_drain_fuel(false, delta)
	prev_pos = global_position


func _apply_drive() -> void:
	_drive_velocity = velocity.rotated(get_world_rotation())
	_drive_velocity *= _spin_dir
	GlobalRefs.vehicle.base_velocity += _drive_velocity


func _remove_drive() -> void:
	vehicle.base_velocity -= _drive_velocity
	_drive_velocity = Vector2.ZERO


func _on_map_touched(_body: Node2D) -> void:
	touching_map = true
	is_spinning = toggled


func _on_map_untouched(_body: Node2D) -> void:
	touching_map = false
	is_spinning = false


func toggle(toggle_on: bool = not toggled) -> void:
	if toggled == toggle_on:
		return
	super(toggle_on)
	is_spinning = toggled and touching_map


func _make_shape_fit()-> bool:
	# don't shrink the shape or else vehicle will drop lower
	return false
