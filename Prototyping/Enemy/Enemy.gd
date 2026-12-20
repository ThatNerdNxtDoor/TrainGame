## A variation of [CharacterBody3D] that comes pre-built with 4 sets of default navigation behavior
## that can be customised in the inspector.
extends CharacterBody3D
class_name Enemy

##The archetype of navigation behavior the enemy engages in when there are no targets to pursue.
enum NavBehavior {
	## The Actor will remain stationary, effectively disabling its navigation until it has something
	## to pursue.
	IDLE,
	## The Actor moves directly to the specified target position. This position can be set with 
	## [method set_target_position]. This can be used for an enemy walking into position and staying
	## there, or an npc that is being controlled by a player (such as troops in an RTS game).
	DIRECT,
	## The Actor will wander to randomly determined points within a specified circular range within 
	## a specified anchor point. The [param nav_time] will determine how long it will take before a
	## new wandering point is be generated. The Actor will not move beyond this range, and will attempt to
	## re-enter the range if the Actor leaves it.
	WANDERING, 
	## The Actor will move through a set of specified points in a patrol routine. The [param nav_time] will
	## be used to determine how long the Actor will stay at a destination point when it arrives 
	## there. If the actor is moved away from that point, it will attempt to return to it. 
	PATROLLING}

#---------------------------------------------------------------------------------------------------
#---------------------------------------------------------------------------------------------------
@export_category("Stats")

##The health of the enemy. Everytime it receives damage, it will check if it's health is still above
## 0, in which case it will call [param death()]
@export var health : float = 10.0
#TODO: For the damage types, make them a resource type with a percent modifier to determine how much
# the weakness/resistance affects the damage.
##The damage type(s) the enemy is vulnerable to, taking more damage.
@export var vulnerable : Array[String]
##The damage type(s) the enemy is resistant to, taking less damage.
@export var resistant : Array[String]

#---------------------------------------------------------------------------------------------------
#---------------------------------------------------------------------------------------------------
@export_category("Navigation")
## The preset behavioral nature of the Actor. When not pursuing a target position, this is the
## default behavior of the Actor.
@export var nav_behavior: NavBehavior = NavBehavior.DIRECT

#---------------------------------------------------------------------------------------------------
@export_group("Universal")

## The [NavigationAgent3D] Node the Actor uses for pathfinding.
@export var nav_agent : NavigationAgent3D

## The [Timer] Node the Actor Uses when [param NavBehavior.PATROLLING] or [param NavBehavior.WANDERING].
## Signal connections are automatically made in [method _ready].
@export var nav_timer : Timer

## Pauses navigation for when the movement is manually handles, such as jumping through a
## [NavigationLink3D].
var pause_navigation : bool = false

## The amount of time (in seconds) the [param nav_timer] will be set to. This effects how long the Actor waits
## until choosing a new spot to wander to when [param NavBehavior.WANDERING], or how long the Actor 
## waits until moving to the next patrol point when [param NavBehavior.PATROLLING].
@export_range(1.0, 60.0) var nav_time : float = 5.0

## The movement speed of the Actor.
@export var movement_speed : float = 2.0

## The multiplicative factor for the [param movement_speed] of the Actor. Add or subtract from this
## value to represent speed up or slow down effects.
var speed_factor : float = 1

## Uses the [param default_gravity] setting from the ProjectSettings folder.
var gravity = ProjectSettings.get_setting("physics/3d/default_gravity")

## The position that the Actor is moving towards when not pursuing.
var base_movement_goal: Vector3

## Enables or disables the Velocity Clamp on the actor. The Velocity Clamp anchors the Actor's speed
## by "clamping" their [param velocity]. When disabled, the actor will add their velocity rather
## than set it when calculating movement, giving it a slippery acceleration effect. Can be 
## temporarily disabled to simulate pushing or other movement-manipulating abilities.
@export var vel_clamp : bool = true

## Determinees if the [param vel_clamp] will be re-enabled when the Actor touches the ground. This
## allows the Actor to automatically return to its normal movement after being pushed around or
## otherwise launched of the ground. Disable this if you want to achieve an effect similar to ice sliding.
@export var ground_clamp : bool = true

#---------------------------------------------------------------------------------------------------
@export_subgroup("Jumping")
## Determines if the Actor can jump. If the next position in the nav path requires vertical movement,
## the Actor can jump with a predefined [param jump_velocity].
@export var can_jump : bool = true

## The vertical launch velocity the Actor will jump with.
@export var jump_velocity : float = 6.0

## The multiplicative factor for the [param jump_velocity]. Add or subtract from this value to 
## increase or decrease the jump's vertical launch velocity
var jump_factor : float = 1

#---------------------------------------------------------------------------------------------------
@export_group("Patrolling")

## Determines if the [param patrol_index] will start at a random index in the array. If False, it
## will start from [param patrol_index].
@export var random_start_index : bool = false

## An array of Vector3 points that the [param NavBehavior.PATROLLING] Nav Behavior uses. Each
## Vector3 corresponds to a global position. The Nav Behavior resets to index 0 after reaching the
## end of the array.
@export var patrol_route : Array[Vector3] = [Vector3(0, 0, 0)]

## The current destination index of the [param patrol_route]. Can be set at export to
## determine starting index if [param random_start_index] is false.
@export var patrol_index : int = 0

#---------------------------------------------------------------------------------------------------
@export_group("Wandering")

## Defines the central point of the wandering range of the Actor during its [param NavBehavior.WANDERING] Nav Behavior.
@export var anchor_point : Vector3 = Vector3(0, 0, 0)

## The circular range in which a wandering point can be defined for the Actor during its
## [param NavBehavior.WANDERING] Nav Behavior.
@export var wander_range : float = 15.0

#---------------------------------------------------------------------------------------------------
@export_group("Pursuit")

## An [Area3D] that respresents the "aggro range" of the Actor. When a valid target enters
## the [param aggro_area], the Actor will begin to pursue it. If the Actor is not meant to pursue
## anything, then this value can be left null.
@export var aggro_area : Area3D

## An [Area3D] that denotes the area in which the actor will automatically aggro onto a valid target,
## regardless of orientation. 
@export var proximity_aggro_area : Area3D

## When a valid target falls into the aggro range of the Actor, it will tag that entity and use its
## location to pursue it. The variable also determines if the actor is in pursuit mode or not, as
## a null [param pursuit_entity] means the Actor has no reason to continue pursuing.
var pursuit_entity : Node3D

## The angle that the aggro check looks within to determine the viability of
@export_range(0, 180) var aggro_angle : float = 70.0

## The distance the Actor will stay in from the target position. If the target comes closer or
## moves father than the engage distance, the Actor will move to the intended distance
@export var engage_distance : float = 4.0

## The max distance the Actor can be from the [oaram pursuit_entity]. If the pursuit entity leaves
## this range, the Actor returns to normal behavior.
@export var pursuit_distance : float = 10.0

## The last known position of the target before the Actor lost aggro. The Actor will attempt to reach
## that psotion before fully returning to normal behavior.
var last_target_pos : Vector3 = Vector3.ZERO
#---------------------------------------------------------------------------------------------------
#---------------------------------------------------------------------------------------------------
# Main Functions

## Sets the position of the navigation target for the Actor.
func set_target_position(target_pos : Vector3):
	#print("new target")
	nav_agent.target_position = target_pos

## Activates the pursuit mode for the Actor. The Actor will continue to move towards the 
## [param pursuit_entity]'s position until the target is at the specified [param engage_distance].
## To function, it is best to have a [CollisionShape3D] to call the function when a valid target enters
## it.
func pursue(target : Node3D):
	#TODO: Change pursuing to have an aggro variable to decide what the enemy should be fighting when
	#	when against multiple opponents.
	# If it is not already pursuing something else, then it will save where it was originally going
	# so that it can return there when the pursuit is over.
	if pursuit_entity == null:
		base_movement_goal = nav_agent.target_position
	
	pursuit_entity = target
	nav_timer.paused = true

## Ends the pursuit of the target, returning to normal behavior.
func end_pursue():
	pursuit_entity = null
	nav_timer.paused = false
	set_target_position(base_movement_goal)

## Performs universal setup for enemy components and signals.
func enemy_actor_setup():
	# Connect the navigation agent to its needed functions.
	nav_agent.target_reached.connect(_on_navigation_agent_3d_target_reached)
	nav_agent.link_reached.connect(_on_navigation_link_reaced)
	nav_agent.path_desired_distance = 1.5
	nav_agent.target_desired_distance = 1.5
	
	# Connect the navigation timer to the needed functions.
	nav_timer.timeout.connect(_nav_timer_timeout)
	nav_timer.wait_time = nav_time
	nav_timer.one_shot = true
	
	# Connect the aggro area (if it exists).
	if aggro_area != null:
		aggro_area.body_entered.connect(_aggro_entered)
	if proximity_aggro_area != null:
		proximity_aggro_area.body_entered.connect(_aggro_entered)
	
	# Wait for the physics frame in the scene to be initialized.
	await get_tree().physics_frame

##Begins the navigation by giving an initial target.
func enemy_start_navigation():
	match(nav_behavior):
		NavBehavior.WANDERING:
			( set_target_position(Vector3(anchor_point.x + randf_range(-wander_range, wander_range),
			anchor_point.y, anchor_point.z + randf_range(-wander_range, wander_range))) )
			nav_timer.start()
		NavBehavior.PATROLLING:
			set_target_position(patrol_route[randi_range(0, patrol_route.size() - 1) if random_start_index else 0])

# Called when the node enters the scene tree for the first time.
func _ready():
	#Prepare enemy components for use
	enemy_actor_setup.call_deferred()
	enemy_start_navigation()

## Called every frame. 'delta' is the elapsed time since the previous frame.
func _physics_process(delta):
	if not is_on_floor():
		velocity.y -= gravity * delta
	else:
		pause_navigation = false
		if ground_clamp:
			vel_clamp = true
	
	if !pause_navigation:
		behavior_calculation()
	nav_agent.is_target_reachable()
	movement_calculation(delta)
	move_and_slide()

## Calculates the target position based on the Actor's behavioral subset.
func behavior_calculation():
	#If the actor is pursuing a pursuit_enity, attempt to resolve that first
	if pursuit_entity != null && last_target_pos == Vector3.ZERO:
		# If pursuit_entity is out of pursuit_range, the Actor will end its pursuit.
		if global_position.distance_to(pursuit_entity.global_position) > pursuit_distance:
			last_target_pos = pursuit_entity.global_position
		# If pursuit_entity is not within the engage_distance, it will attempt to move closer or 
		# farther away.
		elif engage_distance > global_position.distance_to(pursuit_entity.global_position):
			( set_target_position(global_position + ( global_position.direction_to(pursuit_entity.global_position).normalized()
			* -(global_position.distance_to(pursuit_entity.global_position))) ) )
		elif global_position.distance_to(pursuit_entity.global_position) > engage_distance + .1:
			set_target_position(pursuit_entity.global_position)
		else:
			set_target_position(global_position)
	else:
		pass
		# Any special fram-by-frame behavior will be here.
		#match(nav_behavior):
		#	NavBehavior.IDLE:
		#		pass
		#	NavBehavior.DIRECT:
		#		pass
		#	NavBehavior.WANDERING:
		#		pass
		#	NavBehavior.PATROLLING:
		#		pass

##Calculates the movement velocity of the Actor based on its current postion and the target position.
func movement_calculation(delta):
	if nav_agent.is_navigation_finished() && vel_clamp:
		velocity.x = 0.0
		velocity.z = 0.0
	else:
		#The Actor's current position.
		var current_actor_position : Vector3 = global_position
		#The next point in the navigation path according to the nav agent.
		var next_path_position : Vector3 = nav_agent.get_next_path_position()
		#The next point in the nav path is 'flattened' to the current y position to give a
		# normalized x and z vector.
		var next_path_pos_flattened : Vector3 = Vector3(next_path_position.x, current_actor_position.y, next_path_position.z)
		
		#The Actor is made to face the direction of who it is pursuing, if that is nobody, it will
		# face the direction it will move in. If it is at its destination, it  will not look because
		# it connot look into its own position.
		if (pursuit_entity != null):
			if (last_target_pos != Vector3.ZERO):
				self.look_at(Vector3(last_target_pos.x, current_actor_position.y, last_target_pos.z))
			else:
				self.look_at(Vector3(pursuit_entity.position.x, current_actor_position.y, pursuit_entity.position.z))
		elif (self.global_position != next_path_pos_flattened):
			self.look_at(next_path_pos_flattened)
		if vel_clamp:
			velocity.x = current_actor_position.direction_to(next_path_pos_flattened).x * (movement_speed)
			velocity.z = current_actor_position.direction_to(next_path_pos_flattened).z * (movement_speed)
		else:
			velocity.x += current_actor_position.direction_to(next_path_pos_flattened).x * (movement_speed) * delta
			velocity.z += current_actor_position.direction_to(next_path_pos_flattened).z * (movement_speed) * delta
		
		#If the Actor can jump, it will do so if it needs to reach its target.
		if ((current_actor_position.direction_to(next_path_position).y >= 0.0) &&
		(abs(current_actor_position.direction_to(next_path_position).x) < 0.01 &&
		abs(current_actor_position.direction_to(next_path_position).z) < 0.01) && 
		is_on_floor() && can_jump):
			velocity.y = jump_velocity

##The basic function to deal damage to the enemy
#TODO: Add damage types and resistances that can affect how much is dealt.
func damage(amount):
	health -= amount
	if health <= 0:
		death()

##The action(s) an enemy performs on death. Meant to be overwritten with any unique death effects.
func death():
	queue_free()

#---------------------------------------------------------------------------------------------------
#Signal Functions

##Triggers when the Actor reaches its target destination.
func _on_navigation_agent_3d_target_reached(destination):
	print("destination")
	#If the Actor is patrolling and is not pursuing anything, then it should be stationary.
	if pursuit_entity == null:
		nav_timer.start()
	elif destination.position == last_target_pos:
		last_target_pos = Vector3.ZERO
		end_pursue()

##Triggers when the Actor reaches a navigation link (ie jumping up to a platform or across a pit.
func _on_navigation_link_reaced(details : Dictionary):
	print("Link Reached")
	pause_navigation = true
	if (details["link_exit_position"].y > details["link_entry_position"].y):
		print("jump?")
		velocity.y = jump_velocity

##Triggers when the [param nav_timer] is timed out. 
func _nav_timer_timeout():
	print("timeout")
	if nav_behavior == NavBehavior.WANDERING:
		( set_target_position(Vector3(anchor_point.x + randf_range(-wander_range, wander_range),
		anchor_point.y, anchor_point.z + randf_range(-wander_range, wander_range))) )
		nav_timer.start()
	elif nav_behavior == NavBehavior.PATROLLING:
		patrol_index = (patrol_index + 1) % patrol_route.size()
		set_target_position(patrol_route[patrol_index])

##Triggers when a connected body or [Area3D] detects a valid target. When triggered, it activates
## pursuit mode.
func _aggro_entered(body : Node3D):
	#First determine the angle from the enemy to the body to decide if a raycast can be shot.
	var self_position = self.global_position
	var body_position = body.global_position
	var angle_to_body = rad_to_deg(self_position.dot(body_position))
	if abs(angle_to_body) <= aggro_angle or abs(angle_to_body) >= 360 - aggro_angle:
		#Create a raycast towards the body withing the aggro area
		var space = get_world_3d().direct_space_state
		var query = PhysicsRayQueryParameters3D.create(
					self.global_position,
					body.global_position)
		query.exclude = [self]
		var collision = space.intersect_ray(query)
		#If there is a collision, check if it is a valid target
		if collision:
			#if collision.collider.name == "Player": #TODO: Make the check look for the colliders collision layer instead of name
			pursue(body)
