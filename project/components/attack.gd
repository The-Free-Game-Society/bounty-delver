class_name Attack
extends Area2D

@export var bullet_prefab: PackedScene
@export var effect_prefab: PackedScene
@export var max_uses: int = 0
@export var cooldown: float = 1
@export var amount: int = 1
@export var spread: float = 0
@export var check_for_groups: bool = true
@export var target_groups: Array[StringName]
@export var can_use: bool = false
@export var auto_aim: bool = false
@export var melee: bool = false
@export var damage: float = 0
@export var dir_based: StringName = ""

var _uses: int = 0
var _elapsed: float = 0
var new_rotation: float
var suitable_hitboxes: Array[Hitbox] = []

@onready var _parent: Node2D = get_parent()


func _ready() -> void:
	monitorable = false
	monitoring = true
	collision_layer = 0
	collision_mask = 4
	if check_for_groups:
		area_entered.connect(_on_area_entered)
		area_exited.connect(_on_area_exited)


func _physics_process(delta: float) -> void:
	_elapsed += delta
	if _elapsed >= cooldown:
		_elapsed = cooldown
	if can_use and _elapsed >= cooldown:
		_elapsed = 0
		_use()

	if dir_based:
		#new_rotation = _parent.last_move_dir.angle()
		new_rotation = _parent.get(dir_based).angle()
		global_rotation = new_rotation
	else:
		new_rotation = global_rotation


func _on_area_entered(area: Area2D) -> void:
	if (area is Hitbox
			and not _parent.is_ancestor_of(area)
			and Utils.is_in_any_group(area, target_groups)):
		suitable_hitboxes.push_back(area as Hitbox)


func _on_area_exited(area: Area2D) -> void:
	if area is Hitbox and area in suitable_hitboxes:
		suitable_hitboxes.erase(area)


func _use():
	if check_for_groups and suitable_hitboxes.is_empty():
		return

	if auto_aim and not suitable_hitboxes.is_empty():
		var min_dist: float = INF
		var min_hitbox: Hitbox = null
		for i in suitable_hitboxes:
			var dist: float = i.global_position.distance_to(global_position)
			if dist < min_dist:
				min_dist = dist
				min_hitbox = i
				new_rotation = (i.global_position - global_position).angle()
		if melee and min_hitbox:
			min_hitbox.hit(damage)
	if effect_prefab:
		Utils.spawn(effect_prefab, global_position, new_rotation)
	if bullet_prefab:
		for i in range(amount):
			var new_bullet: Bullet = Utils.spawn(bullet_prefab, global_position, new_rotation)
			new_bullet.velocity *= Vector2.RIGHT.rotated(new_rotation + randf_range(-spread / 2, spread / 2))
			new_bullet.target_groups = target_groups
			new_bullet.source = _parent
	if max_uses:
		_uses += 1
		if _uses >= max_uses:
			_parent.queue_free()


func toggle(toggle_on: bool = not can_use) -> void:
	can_use = toggle_on
