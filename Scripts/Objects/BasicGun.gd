extends Node3D

@export var bullet: PackedScene;
@export var fire_rate: float = 1;
@export var bullet_speed: float = 20;
@export var bullet_spread: float = 0.1;

var bullet_recov = 0;
@onready var bullet_spawn = $BulletSpawnPoint

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	bullet_recov -= delta;
	if Input.is_action_pressed("fire") && bullet_recov <= 0:
		bullet_recov = 1/fire_rate;
		#print("fire")
		fire_gun()
	pass
	
func fire_gun ():
	var bull = bullet.instantiate();
	get_parent().creation_target.add_child(bull);
	bull.global_position = bullet_spawn.global_position;
	var bullet_force = global_basis.z * -bullet_speed
	bullet_force += global_basis.x * (1 - randf() * 2) * bullet_spread * bullet_speed
	bullet_force += global_basis.y * (1 - randf() * 2) * bullet_spread * bullet_speed
	
	bull.apply_central_impulse(bullet_force)
	#bull.velocity = global_basis.z;
	pass
