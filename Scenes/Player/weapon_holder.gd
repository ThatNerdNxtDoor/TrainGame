extends Node3D

@export var creation_ancestor: int = 0;
var creation_target: Node3D = null;
# Called when the node enters the scene tree for the first time.

func _ready() -> void:
	update_created_target()
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass

func update_created_target():
	creation_target = self;
	for i in range(0, creation_ancestor):
		creation_target = creation_target.get_parent()
	print(creation_target.name);
