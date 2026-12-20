extends RigidBody3D

@export var life_time: float = 5;
@export var damage = 2;
@export var collision_lifetime_penulty:float = 2;
# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	body_entered.connect(on_hit)
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	life_time -= delta;
	if life_time <= 0:
		print("b")
		queue_free();
	pass
	
func on_hit(body: Node):
	life_time -= collision_lifetime_penulty;
	var health_manager = body.get_node_or_null("HealthManager");
	if health_manager != null:
		#print("a")
		health_manager.on_hit(self, damage)
		#health_manager.health -= damage;
	#print("a")
	pass
