class_name Prop
extends CharacterBody2D

@export_category("Behavior")
@export var attractable: bool = true
@export var pushable: bool = true
@export var bouncy: bool = true
@export_category("Common settings")
@export var damping: float = 100
@export var sprite: Sprite2D = null
@export var collider: CollisionShape2D = null
@export var button: UIButton = null
@export var visible_notifier: VisibleOnScreenNotifier2D = null
@export var only_on_screen: bool = true

var shape: RectangleShape2D = null
var _velocity: Vector2 = Vector2.ZERO
var base_velocity: Vector2 = Vector2.ZERO

@export_category("Pushable settings")
@export var push_mass: float = 1
@export var push_cap: float = 1000
@export_category("Attractable settings")
@export var ore: Ore

@export var target: Node2D = null:
	set(v):
		if visible_notifier.screen_exited.is_connected(queue_free):
			visible_notifier.screen_exited.disconnect(queue_free)
		target = v

@export var mouse: bool = true
@export var randomize_velocity: bool = true
@export var base_speed: float = 300.0
@export var base_turn_speed: float = 3.0
@export var pickup_distance: float = 11

var _accumulated_error: float = 0.0


func _ready() -> void:
	if mouse:
		button.pressed.connect(target_mouse)
	Editor.started_building.connect(queue_free)
	Editor.finished_building.connect(queue_free)
	collision_layer = 8
	if pushable:
		collision_mask = 10
	else:
		collision_mask = 2
	shape = collider.shape
	if attractable and randomize_velocity:
		_velocity = Vector2.RIGHT.rotated(randf_range(0, TAU)) * base_speed
	if only_on_screen and visible_notifier:
		visible_notifier.screen_exited.connect(queue_free)


func _physics_process(delta: float) -> void:
	if pushable:
		for i in get_slide_collision_count():
			var collision: KinematicCollision2D = get_slide_collision(i)
			var body_collider: Object = collision.get_collider()
			if body_collider is Prop:
				body_collider.apply_push(base_velocity, collision.get_normal())
			elif body_collider is AnimatableBody2D:
				apply_push(collision.get_collider_velocity(), -collision.get_normal())
	if bouncy:
		if is_on_wall():
			_velocity = _velocity.bounce(get_wall_normal())
	var length: float = _velocity.length_squared()
	if length > 0:
		var friction_force: float = damping * delta
		if length <= friction_force * friction_force:
			_velocity = Vector2.ZERO
		else:
			_velocity -= _velocity.normalized() * friction_force
	if attractable and target:
		if repel_timer <= 0:
			repel_timer = 0
			var to_target: Vector2 = target.global_position - global_position
			var distance: float = to_target.length()
			if distance < pickup_distance:
				_picked_up()
				queue_free()
				return
			var target_angle: float = to_target.angle()
			var current_angle: float = _velocity.angle()
			var angle_error: float = abs(angle_difference(current_angle, target_angle)) / PI
			var dist_factor: float = clamp(200 / distance, 0.0, 3)
			_accumulated_error = clamp(
				_accumulated_error + (angle_error - _accumulated_error * 0.5) * delta,
				0.0, 1.0
			)
			var speed: float = base_speed * (1.0 + dist_factor) * (1.0 - angle_error * 0.7)
			var turn: float = base_turn_speed * (1.0 + dist_factor) * (1.0 + angle_error * 3 + _accumulated_error * 3)
			var new_angle: float = rotate_toward(current_angle, target_angle, turn * delta)
			_velocity = Vector2.RIGHT.rotated(new_angle) * speed
		else:
			repel_timer -= delta
	else:
		if not is_on_floor():
			base_velocity += get_gravity() * delta
		else:
			base_velocity.y = 0
			if not bouncy:
				_velocity.y = 0
	velocity = _velocity + base_velocity
	move_and_slide()


func make_ghost() -> void:
	collision_layer = 0
	collision_mask = 0


func apply_push(pusher_velocity: Vector2, collision_normal: Vector2) -> void:
	if pusher_velocity.length() == 0:
		return
	var push_dir: Vector2 = -collision_normal.normalized()
	var push_strength: float = pusher_velocity.dot(push_dir)
	if push_strength <= 0:
		return
	var impulse: Vector2 = push_dir * push_strength / push_mass
	_velocity = (_velocity + impulse).limit_length(push_cap)


var repel_timer: float = 0


func target_mouse() -> void:
	target = GlobalRefs.mouse
	button.hide()
	make_ghost()
	var away: Vector2 = (global_position - target.global_position).normalized()
	apply_push(away * 5000, -away)
	repel_timer = 0.1


# TODO verify that this is correct now, formerly this function expected a parameter and was public
# for some reason
func _picked_up() -> void:
	GlobalRefs.level.add_resource(ore)
