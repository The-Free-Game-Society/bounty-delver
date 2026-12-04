extends AnimationPlayer

@export var walk_threshold: float = 10.0
@export var character: CharacterBody2D = null
@export var target: Node2D = null

var last_dir: int = 1

func _physics_process(_delta: float) -> void:
	if is_animation_active() and current_animation.begins_with("flip"):
		return
	
	if character.velocity.x > 0 and last_dir != 1:
		last_dir = 1
		_switch_to("flip-r")
		return
	if character.velocity.x < 0 and last_dir != -1:
		last_dir = -1
		_switch_to("flip-l")
		return
	
	if character.velocity.length() > walk_threshold:
		_switch_to("walk")
	else:
		target.rotation = 0
		if last_dir == 1:
			_switch_to("idle-r")
		else:
			_switch_to("idle-l")

func _switch_to(anim_name: String) -> void:
	if current_animation == anim_name:
		return
	play(anim_name)
