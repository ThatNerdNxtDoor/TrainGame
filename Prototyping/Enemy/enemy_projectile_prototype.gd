extends RigidBody3D
class_name EnemyProjectile

@export var collision_box : Area3D

@export var projectile_mesh : MeshInstance3D

@export var lifetime_timer : Timer

##The damage of the projectile.
@export var damage : int = 10

#--------------------------------------------------------------------------------------------------#
@export_group("Initial Force")

## The base force multiplier the projectile is shot at by its firer.
@export var base_force : float = 8

## The floor of the random multipler that affects projectile force. Must be smaller than
## [param random_force_ceiling].
@export_range(0, 10, .01, "prefer_slider") var random_force_floor = 1.0

## The ceiling of the random multiplier that affects projectile force. Must be larger than
## [param random_force_floor].
@export_range(1, 10,.01, "prefer_slider") var random_force_ceiling = 1.0

# Called when the node enters the scene tree for the first time.
func _ready():
	collision_box.body_entered.connect(projectile_collision)
	lifetime_timer.timeout.connect(end_lifetime)
	pass # Replace with function body.

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _physics_process(delta):
	look_at(self.transform.origin + linear_velocity.normalized(), Vector3.UP)
	pass

func connect_signals():
	
	pass

func projectile_collision(body : Node):
	if body.has_method("damage"): #If the target can be damaged by the enemy, it will deal that damage.
		body.damage(damage)
	print("Projectile Hit")
	self.queue_free()

func end_lifetime():
	self.queue_free()
