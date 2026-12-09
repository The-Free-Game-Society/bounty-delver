class_name Bullet
extends Area2D

enum RotationMode {
	STILL,
	MATCH_VELOCITY,
	SPINNING,
	RANDOM,
}
enum HomingMode {
	NONE,
	GRAVITY,
	REPULSE,
	SEEK_NODE,
	SEEK_NEAREST,
	ORBIT,
}

@export_custom(PROPERTY_HINT_LINK, "suffix:") var velocity: Vector2 = Vector2.ONE
@export var target_groups: Array[StringName] = []
@export var single_frame: bool = false
@export var max_piercing: int = 1
@export var only_on_screen: bool = true
@export var damage: float = 1
@export var effect_prefab: PackedScene
@export var rotation_mode: RotationMode = RotationMode.STILL
@export var spinning_coeff: float = 10
@export var homing_mode: HomingMode = HomingMode.NONE
@export var gravity_strength: float = 200
@export var target_point: Vector2 = Vector2.ZERO
@export var homing_target: Node2D = Editor.current_grid
@export var turn_speed: float = 3.0
@export var max_steering: float = 0.0
@export var orbit_radius: float = 80.0
@export var orbit_speed: float = 200.0

var _piercing: int = 0
var source: Node2D = self


func _ready() -> void:
	monitorable = true
	monitoring = true
	collision_layer = 0
	collision_mask = 6
	if only_on_screen:
		var on_screen_notifier: VisibleOnScreenNotifier2D = VisibleOnScreenNotifier2D.new()
		add_child(on_screen_notifier)
		on_screen_notifier.screen_exited.connect(queue_free)
	area_entered.connect(_on_area_entered)
	body_entered.connect(_on_body_entered)
	match rotation_mode:
		RotationMode.MATCH_VELOCITY:
			global_rotation = velocity.angle()
		RotationMode.RANDOM:
			global_rotation = randf_range(0, TAU)


func _physics_process(delta: float) -> void:
	match rotation_mode:
		RotationMode.MATCH_VELOCITY:
			global_rotation = velocity.angle()
		RotationMode.SPINNING:
			global_rotation += delta * spinning_coeff
	match homing_mode:
		_:
			pass
	if single_frame:
		_destroy()
	if not velocity.is_zero_approx():
		global_position += velocity * delta


func _on_area_entered(area: Area2D) -> void:
	if area is Hitbox and Utils.is_in_any_group(area, target_groups):
		#if is_instance_valid(source) and not source.is_ancestor_of(area):
		area.hit(damage)
		if max_piercing:
			_piercing += 1
			if _piercing >= max_piercing:
				_destroy()


func _on_body_entered(_body: Node2D) -> void:
	_destroy()


func _destroy() -> void:
	queue_free()
	if effect_prefab:
		Utils.spawn(effect_prefab, global_position, global_rotation)
