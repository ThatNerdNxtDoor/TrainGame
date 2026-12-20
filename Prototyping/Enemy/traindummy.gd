extends StaticBody3D
##NOTE: This is a temporary file to figure out how the enemies will behave with attacking the train,
##		inlcuding:
##		- Attacking different part of the mesh rather than attacking the progrmmmed pos of the train.
##		- Pathfinding to differnt parts of the train rather than the programmed pos of the train.
##		- How the enemies will choose which train car to attack.
##		- General testing of enemy attacks/projectiles.
## When these objectives are complete, they'll be put into the train's actual scripting for damage

var health : float = 1000

# Called when the node enters the scene tree for the first time.
func _ready():
	pass # Replace with function body.

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta):
	pass

func damage(value):
	health = clampf(health, 0, health - value)
	if health == 0:
		self.queue_free()
