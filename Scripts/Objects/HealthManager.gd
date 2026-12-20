extends Node

class_name HealthManager

@export var health = 20;
@onready var health_max = health;

@export var remove_on_death = true;
signal was_hit;

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass
	
func on_hit(body, damage):
	health -= damage;
	was_hit.emit(body, damage)
	if health <= 0 && remove_on_death:
		get_parent().queue_free();
	pass
