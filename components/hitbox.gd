class_name Hitbox
extends Area2D

@export var health: float = 5.0
@export var group: String = ""
@export var remove_on_death: bool = true

@export var poisoned: bool = false:
	set(v):
		poisoned = v
		set_physics_process(v)

@export var poison_coeff: float = 1

var being_destroyed: bool = false

@onready var _parent: Node2D = get_parent()


func _ready() -> void:
	if group:
		add_to_group(group)
	monitoring = false
	monitorable = true
	collision_layer = 4
	collision_mask = 0
	set_physics_process(poisoned)


func _physics_process(delta: float) -> void:
	hit(delta * poison_coeff)


func hit(amount: float) -> void:
	health -= amount
	if health <= 0 and not being_destroyed:
		being_destroyed = true
		if remove_on_death:
			_parent.queue_free()
