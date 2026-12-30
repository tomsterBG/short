## A 3D character that can be controlled by input actions.
##
## Supports both floating ([constant CharacterBody3D.MOTION_MODE_FLOATING]) and grounded ([constant CharacterBody3D.MOTION_MODE_GROUNDED]) movement, optional acceleration, speed modifiers, stair stepping, gravity, jumping, crouching, climbing, head bobbing, and mouse look.
##[br]Each feature is toggleable in the inspector and in code.
##[br][br][note]This assumes that the [Physics] class exists.[/note]

@tool
class_name ShortCharacter3D extends CharacterBody3D


#region signals
## Emitted when [member jump_action] is pressed, even if [method can_jump] returns [code]false[/code].
signal jump_pressed()

## Emitted when [method jump] actually executes.
signal jumped()

## Emitted when [member is_crouching] changes.
signal crouch_changed(is_crouching: bool)
#endregion signals


#region enums
## Controls when movement simulation runs automatically.
enum SimulationMode {
	## Simulates inside [method Node._physics_process]. Recommended for [CharacterBody3D].
	PHYSICS_PROCESS,
	## Simulates inside [method Node._process].
	PROCESS,
	## Does not simulate automatically. Call [method simulate_movement] manually.
	MANUAL,
}

## Controls how acceleration and deceleration are configured.
enum MoveAccelMode {
	## Keeps [member move_acceleration] and [member move_deceleration] fixed when [member move_speed] changes.
	ACCELERATION,
	## Keeps [member move_accel_time] and [member move_decel_time] fixed when [member move_speed] changes.
	TIME,
}

## Controls how jump strength is configured.
enum JumpStrengthMode {
	## Keeps [member jump_height] fixed when gravity changes, and adapts to area gravity overrides.
	HEIGHT,
	## Uses [member jump_velocity] directly in [code]meters/second[/code].
	VELOCITY,
}
#endregion enums


#region variables
## Controls when movement simulation and [method CharacterBody3D.move_and_slide] run.
@export var simulation_mode: SimulationMode = SimulationMode.PHYSICS_PROCESS

## Master runtime input gate. When [code]false[/code], player input actions are ignored even when features are on.
@export var input_on: bool = true

@export_group("Move", "move_")

## Enables moving the character via input actions.
@export_custom(PROPERTY_HINT_GROUP_ENABLE, "") var move_on: bool = false:
	set(value): move_on = value; _warn()

## Movement speed in [code]meters/second[/code]. Can't be negative.
@export_custom(PROPERTY_HINT_NONE, "suffix:m/s") var move_speed: float = 4.0: set = set_move_speed

## Acceleration and deceleration multiplier while airborne ([code]!is_on_floor()[/code] and not climbing).
@export_range(0.0, 1.0) var move_air_control: float = 1.0:
	set(value): move_air_control = clampf(value, 0.0, 1.0)

## Orientation source used by [method get_move_direction].
@export var move_basis_node: Node3D

## Action for moving left.
@export_custom(PROPERTY_HINT_INPUT_NAME, "") var move_left: StringName = &"":
	set(value): move_left = value; _warn()

## Action for moving right.
@export_custom(PROPERTY_HINT_INPUT_NAME, "") var move_right: StringName = &"":
	set(value): move_right = value; _warn()

## Action for moving forward.
@export_custom(PROPERTY_HINT_INPUT_NAME, "") var move_forward: StringName = &"":
	set(value): move_forward = value; _warn()

## Action for moving backward.
@export_custom(PROPERTY_HINT_INPUT_NAME, "") var move_back: StringName = &"":
	set(value): move_back = value; _warn()

## Action for moving up. Ignored when [member CharacterBody3D.motion_mode] is [constant CharacterBody3D.MOTION_MODE_GROUNDED].
@export_custom(PROPERTY_HINT_INPUT_NAME, "") var move_up: StringName = &"":
	set(value): move_up = value; _warn()

## Action for moving down. Ignored when [member CharacterBody3D.motion_mode] is [constant CharacterBody3D.MOTION_MODE_GROUNDED].
@export_custom(PROPERTY_HINT_INPUT_NAME, "") var move_down: StringName = &"":
	set(value): move_down = value; _warn()

@export_subgroup("Acceleration", "move_")

## Enables gradual acceleration and deceleration instead of instant velocity changes.
@export_custom(PROPERTY_HINT_GROUP_ENABLE, "") var move_accel_on: bool = false

## Determines whether acceleration rates or accel/decel times remain fixed when [member move_speed] changes.
@export var move_accel_mode: MoveAccelMode = MoveAccelMode.ACCELERATION

## Acceleration in [code]meters/second^2[/code] when moving. Can't be negative.
@export_custom(PROPERTY_HINT_NONE, "suffix:m/s²") var move_acceleration: float = 20.0:
	set(value): move_acceleration = maxf(value, 0.0)

## Deceleration in [code]meters/second^2[/code] when no move input is held. Can't be negative.
@export_custom(PROPERTY_HINT_NONE, "suffix:m/s²") var move_deceleration: float = 20.0:
	set(value): move_deceleration = maxf(value, 0.0)

## Time in [code]seconds[/code] to reach [member move_speed] from rest. Derived from [member move_acceleration]. Not stored in saved scenes.
@export_custom(PROPERTY_HINT_NONE, "suffix:sec") var move_accel_time: float:
	set(value): move_acceleration = _time_to_rate(maxf(value, 0.0))
	get(): return _rate_to_time(move_acceleration)

## Time in [code]seconds[/code] to stop from [member move_speed]. Derived from [member move_deceleration]. Not stored in saved scenes.
@export_custom(PROPERTY_HINT_NONE, "suffix:sec") var move_decel_time: float:
	set(value): move_deceleration = _time_to_rate(maxf(value, 0.0))
	get(): return _rate_to_time(move_deceleration)

@export_subgroup("Speed Modifiers", "move_")

## Enables move speed modifiers via input actions.
@export_custom(PROPERTY_HINT_GROUP_ENABLE, "") var move_speed_on: bool = false:
	set(value): move_speed_on = value; _warn()

## Action for moving faster.
@export_custom(PROPERTY_HINT_INPUT_NAME, "") var move_faster: StringName = &"":
	set(value): move_faster = value; _warn()

## Action for moving slower.
@export_custom(PROPERTY_HINT_INPUT_NAME, "") var move_slower: StringName = &"":
	set(value): move_slower = value; _warn()

## Move speed multiplier when moving faster.
@export_custom(PROPERTY_HINT_NONE, "suffix:x") var move_speed_fast: float = 1.5

## Move speed multiplier when moving slower.
@export_custom(PROPERTY_HINT_NONE, "suffix:x") var move_speed_slow: float = 0.5

@export_subgroup("Step", "step_")

## Enables stepping up onto low ledges and stairs when [member move_on] is [code]true[/code] in grounded mode.
@export_custom(PROPERTY_HINT_GROUP_ENABLE, "") var step_on: bool = false

## Maximum vertical height in [code]meters[/code] the character can step up. Can't be negative.
@export_custom(PROPERTY_HINT_NONE, "suffix:m") var step_max_height: float = 0.3:
	set(value): step_max_height = maxf(value, 0.0)

## Horizontal look-ahead distance in [code]meters[/code] used to verify a walkable surface on top of a step. Can't be negative.
@export_custom(PROPERTY_HINT_NONE, "suffix:m") var step_probe_distance: float = 0.25:
	set(value): step_probe_distance = maxf(value, 0.0)

## Minimum surface normal alignment with [member CharacterBody3D.up_direction] required to step onto a surface.
@export_range(0.0, 1.0) var step_min_normal_y: float = 0.71:
	set(value): step_min_normal_y = clampf(value, 0.0, 1.0)

@export_group("Gravity", "gravity_")

## Enables applying [method PhysicsBody3D.get_gravity] to [member CharacterBody3D.velocity].
@export_custom(PROPERTY_HINT_GROUP_ENABLE, "") var gravity_on: bool = false:
	set(value): gravity_on = value; _warn()

## Multiplier applied to [method PhysicsBody3D.get_gravity]. Can't be negative.
@export_custom(PROPERTY_HINT_NONE, "suffix:x") var gravity_multiplier: float = 1.0: set = set_gravity_multiplier

@export_group("Jump", "jump_")

## Enables jumping via [member jump_action]. Calling [method jump] manually still works when [code]false[/code].
@export_custom(PROPERTY_HINT_GROUP_ENABLE, "") var jump_on: bool = false: set = set_jump_on

## Input action for jumping.
@export_custom(PROPERTY_HINT_INPUT_NAME, "") var jump_action: StringName = &"":
	set(value): jump_action = value; _warn()

## Determines whether [member jump_height] or [member jump_velocity] remains fixed when gravity changes, and which defines launch speed.
@export var jump_strength_mode: JumpStrengthMode = JumpStrengthMode.HEIGHT:
	set(value): jump_strength_mode = value; _warn()

## Direct launch speed in [code]meters/second[/code]. Can't be negative.
@export_custom(PROPERTY_HINT_NONE, "suffix:m/s") var jump_velocity: float = 4.9:
	set(value): jump_velocity = maxf(value, 0.0)

## Desired jump peak height in [code]meters[/code] under project gravity. Derived from [member jump_velocity]. Not stored in saved scenes.
@export_custom(PROPERTY_HINT_NONE, "suffix:m") var jump_height: float: get = get_jump_height, set = set_jump_height

## Maximum number of mid-air jumps allowed after leaving the floor. Reset when [method CharacterBody3D.is_on_floor] is [code]true[/code]. Can't be negative.
@export var jump_max_air_jumps: int = 0: set = set_jump_max_air_jumps

## Grace period in [code]seconds[/code] after leaving the floor during which a grounded jump is still allowed. Can't be negative.
@export_custom(PROPERTY_HINT_NONE, "suffix:sec") var jump_coyote_time: float = 0.0:
	set(value): jump_coyote_time = maxf(value, 0.0)

## Duration in [code]seconds[/code] a jump input pressed before landing stays buffered and triggers on touchdown. Can't be negative.
@export_custom(PROPERTY_HINT_NONE, "suffix:sec") var jump_buffer_time: float = 0.0:
	set(value): jump_buffer_time = maxf(value, 0.0)

@export_group("Crouch", "crouch_")

## Enables hold-to-crouch via [member crouch_action].
@export_custom(PROPERTY_HINT_GROUP_ENABLE, "") var crouch_on: bool = false:
	set(value): crouch_on = value; _warn()

## Input action held to crouch.
@export_custom(PROPERTY_HINT_INPUT_NAME, "") var crouch_action: StringName = &"":
	set(value): crouch_action = value; _warn()

## Move speed multiplier while crouching. Suppresses [member move_faster]. Can't be negative.
@export_custom(PROPERTY_HINT_NONE, "suffix:x") var crouch_speed_multi: float = 0.5:
	set(value): crouch_speed_multi = maxf(value, 0.0)

## Optional [CollisionShape3D] using a [CapsuleShape3D] that shrinks while crouching and is used by [method can_stand_up].
@export var crouch_collision_shape: CollisionShape3D:
	set(value): crouch_collision_shape = value; _warn()

## Optional [MeshInstance3D] using a [CapsuleMesh] synced with crouch height.
@export var crouch_mesh_instance: MeshInstance3D

## Optional [Node3D] whose local [code]position.y[/code] interpolates between [member crouch_stand_head_y] and [member crouch_head_y].
@export var crouch_head: Node3D

## Capsule height in [code]meters[/code] when standing upright. Can't be negative.
@export_custom(PROPERTY_HINT_NONE, "suffix:m") var crouch_stand_height: float = 1.8: set = set_crouch_stand_height

## Capsule height in [code]meters[/code] when crouched. Clamped between [code]0.0[/code] and [member crouch_stand_height].
@export_custom(PROPERTY_HINT_NONE, "suffix:m") var crouch_height: float = 1.1:
	set(value): crouch_height = clampf(value, 0.0, crouch_stand_height)

## Local [code]position.y[/code] of [member crouch_head] in [code]meters[/code] when standing upright.
@export_custom(PROPERTY_HINT_NONE, "suffix:m") var crouch_stand_head_y: float = 1.5

## Local [code]position.y[/code] of [member crouch_head] in [code]meters[/code] when crouched.
@export_custom(PROPERTY_HINT_NONE, "suffix:m") var crouch_head_y: float = 0.8

## Smoothing speed in [code]1/seconds[/code] for crouch transitions. Can't be negative.
@export_custom(PROPERTY_HINT_NONE, "suffix:1/s") var crouch_transition_speed: float = 12.0:
	set(value): crouch_transition_speed = maxf(value, 0.0)

@export_group("Climb", "climb_")

## Enables climbing movement when [member is_climbing] is [code]true[/code].
@export_custom(PROPERTY_HINT_GROUP_ENABLE, "") var climb_on: bool = false

## Move speed multiplier while climbing. Can't be negative.
@export_custom(PROPERTY_HINT_NONE, "suffix:x") var climb_speed_multi: float = 1.0:
	set(value): climb_speed_multi = maxf(value, 0.0)

## If [code]true[/code], [member gravity_on] continues to apply while climbing.
@export var climb_apply_gravity: bool = false

@export_group("Bob", "bob_")

## Enables scaling [member bob_animation_player] speed with grounded horizontal speed.
@export_custom(PROPERTY_HINT_GROUP_ENABLE, "") var bob_on: bool = false:
	set(value): bob_on = value; _warn()

## Multiplier from horizontal speed to [member AnimationPlayer.speed_scale]. Can't be negative.
@export_custom(PROPERTY_HINT_NONE, "suffix:x") var bob_speed: float = 0.5:
	set(value): bob_speed = maxf(value, 0.0)

## [AnimationPlayer] driven by [method simulate_bob].
@export var bob_animation_player: AnimationPlayer:
	set(value): bob_animation_player = value; _warn()

@export_group("Look", "look_")

## Enables mouse look via [method apply_look] and [method Node._unhandled_input].
@export_custom(PROPERTY_HINT_GROUP_ENABLE, "") var look_on: bool = false:
	set(value): look_on = value; _warn()

## [Node3D] rotated around its local X axis for pitch. Yaw rotates [code]self[/code] around Y.
@export var look_pivot: Node3D:
	set(value): look_pivot = value; _warn()

## Mouse look sensitivity in [code]radians/pixel[/code] for yaw ([code]x[/code]) and pitch ([code]y[/code]).
@export var look_sensitivity: Vector2 = Vector2(0.005, 0.005)

## Minimum pitch angle of [member look_pivot] in [code]radians[/code].
@export_custom(PROPERTY_HINT_NONE, "suffix:rad") var look_min_pitch: float = -PI / 2.0: set = set_look_min_pitch

## Maximum pitch angle of [member look_pivot] in [code]radians[/code]. Clamped to at least [member look_min_pitch].
@export_custom(PROPERTY_HINT_NONE, "suffix:rad") var look_max_pitch: float = PI / 2.0:
	set(value): look_max_pitch = maxf(value, look_min_pitch)

## If [code]true[/code], [method Node._unhandled_input] ignores mouse motion unless [member Input.mouse_mode] is [constant Input.MOUSE_MODE_CAPTURED].
@export var look_require_captured_mouse: bool = true

## Remaining mid-air jumps. Reset to [member jump_max_air_jumps] when grounded.
var jump_air_jumps_left: int = 0:
	set(value): jump_air_jumps_left = clampi(value, 0, jump_max_air_jumps)

## Remaining coyote jump grace time in [code]seconds[/code].
var jump_coyote_time_left: float = 0.0

## Remaining buffered jump time in [code]seconds[/code].
var jump_buffer_time_left: float = 0.0

## Whether the character is currently crouched or prevented from standing by overhead geometry.
var is_crouching: bool = false

## Set to [code]true[/code] while climbing (for example by an external ladder trigger).
var is_climbing: bool = false

var _jump_queued: bool = false
var _physics_stepped: bool = false
var _step_start_height: float = 0.0
var _is_stepping: bool = false
var _unique_crouch_shape: CapsuleShape3D
var _unique_crouch_mesh: CapsuleMesh
#endregion variables


#region setters
func set_move_speed(value: float) -> void:
	var old_accel_time: float = move_accel_time
	var old_decel_time: float = move_decel_time
	move_speed = maxf(value, 0.0)
	if is_node_ready() and move_accel_mode == MoveAccelMode.TIME:
		move_acceleration = _time_to_rate(old_accel_time)
		move_deceleration = _time_to_rate(old_decel_time)

func set_gravity_multiplier(value: float) -> void:
	var old_height: float = jump_height
	gravity_multiplier = maxf(value, 0.0)
	if is_node_ready() and jump_strength_mode == JumpStrengthMode.HEIGHT:
		jump_height = old_height
	_warn()

func set_jump_on(value: bool) -> void:
	jump_on = value
	if !jump_on:
		_jump_queued = false
		jump_buffer_time_left = 0.0
	_warn()

func set_jump_height(value: float) -> void:
	var gravity_mag: float = _get_default_gravity_mag()
	jump_velocity = sqrt(2.0 * gravity_mag * maxf(value, 0.0)) if gravity_mag > 0.0 else 0.0

func set_jump_max_air_jumps(value: int) -> void:
	var old_max: int = jump_max_air_jumps
	jump_max_air_jumps = maxi(value, 0)
	if !is_node_ready() or is_on_floor() or jump_air_jumps_left == old_max:
		jump_air_jumps_left = jump_max_air_jumps
	else:
		jump_air_jumps_left = mini(jump_air_jumps_left, jump_max_air_jumps)

func set_crouch_stand_height(value: float) -> void:
	crouch_stand_height = maxf(value, 0.0)
	crouch_height = minf(crouch_height, crouch_stand_height)
	_warn()

func set_look_min_pitch(value: float) -> void:
	look_min_pitch = value
	if look_max_pitch < look_min_pitch:
		look_max_pitch = look_min_pitch
#endregion setters


#region getters
func get_jump_height() -> float:
	var gravity_mag: float = _get_default_gravity_mag()
	return (jump_velocity * jump_velocity) / (2.0 * gravity_mag) if gravity_mag > 0.0 else 0.0

## Calculates desired world-space movement direction normalized to length at most [code]1.0[/code].
func get_move_direction() -> Vector3:
	if !input_on: return Vector3.ZERO
	
	var input: Vector3 = Vector3.ZERO
	if move_left: input.x -= Input.get_action_strength(move_left)
	if move_right: input.x += Input.get_action_strength(move_right)
	if move_forward: input.z -= Input.get_action_strength(move_forward)
	if move_back: input.z += Input.get_action_strength(move_back)
	if motion_mode == MOTION_MODE_FLOATING:
		if move_up: input.y += Input.get_action_strength(move_up)
		if move_down: input.y -= Input.get_action_strength(move_down)
	if input.is_zero_approx(): return Vector3.ZERO
	
	var ref_basis: Basis = move_basis_node.global_basis if move_basis_node else global_basis
	if motion_mode == MOTION_MODE_FLOATING:
		return (ref_basis * input).limit_length(1.0)
	
	var up_dir: Vector3 = _get_up_dir()
	var back: Vector3 = ref_basis.z.slide(up_dir).normalized()
	var right: Vector3 = ref_basis.x.slide(up_dir).normalized() if back.is_zero_approx() else up_dir.cross(back)
	if back.is_zero_approx():
		back = right.cross(up_dir)
	if climb_on and is_climbing:
		input = Vector3(input.x, -input.z, 0.0)
	return (Basis(right, up_dir, back) * input).limit_length(1.0)

## Calculates desired movement speed multiplier from speed modifiers, crouch, and climb state.
func get_move_speed_multi() -> float:
	var result: float = 1.0
	if crouch_on and is_crouching:
		result *= crouch_speed_multi
	if climb_on and is_climbing:
		result *= climb_speed_multi
	if move_speed_on and input_on:
		if move_faster and Input.is_action_pressed(move_faster) and !(crouch_on and is_crouching):
			result *= move_speed_fast
		if move_slower and Input.is_action_pressed(move_slower):
			result *= move_speed_slow
	return result

## Returns the velocity component perpendicular to [member CharacterBody3D.up_direction].
func get_horizontal_velocity() -> Vector3:
	return velocity.slide(_get_up_dir())

## Returns the horizontal speed in [code]meters/second[/code].
func get_horizontal_speed() -> float:
	return get_horizontal_velocity().length()

## Returns the launch speed in [code]meters/second[/code] based on [member jump_strength_mode].
func get_jump_speed() -> float:
	if jump_strength_mode == JumpStrengthMode.VELOCITY:
		return jump_velocity
	var gravity_mag: float = _get_effective_gravity().length()
	return sqrt(2.0 * gravity_mag * jump_height) if gravity_mag > 0.0 else 0.0

## Returns [code]true[/code] if [member crouch_action] is currently held and [member input_on] is [code]true[/code].
func get_wants_crouch() -> bool:
	return input_on and crouch_action != &"" and Input.is_action_pressed(crouch_action)
#endregion getters


#region methods
## Returns [code]true[/code] if the character is currently allowed to jump. Override to customize jump conditions.
func can_jump() -> bool:
	if climb_on and is_climbing: return false
	return is_on_floor() or jump_air_jumps_left > 0 or jump_coyote_time_left > 0.0

## Attempts to jump if [method can_jump] returns [code]true[/code]. Returns [code]true[/code] if the jump executed.
func jump() -> bool:
	if !can_jump(): return false
	_jump_logic()
	jumped.emit()
	return true

## Returns [code]true[/code] if there is enough vertical clearance above the crouched capsule to stand up.
func can_stand_up() -> bool:
	if !is_inside_tree() or !crouch_collision_shape or !(crouch_collision_shape.shape is CapsuleShape3D):
		return true
	var check_height: float = crouch_stand_height - crouch_height
	if check_height <= 0.01:
		return true
	var capsule: CapsuleShape3D = crouch_collision_shape.shape as CapsuleShape3D
	var check_shape := CylinderShape3D.new()
	check_shape.radius = capsule.radius * 0.95
	check_shape.height = check_height
	var up_dir: Vector3 = _get_up_dir()
	var query_basis: Basis = Basis.IDENTITY if up_dir.is_equal_approx(Vector3.UP) else Basis(Quaternion(Vector3.UP, up_dir))
	var params := PhysicsShapeQueryParameters3D.new()
	params.shape = check_shape
	params.collision_mask = collision_mask
	params.exclude = [get_rid()]
	params.transform = Transform3D(query_basis, global_position + up_dir * (crouch_height + check_height * 0.5))
	return get_world_3d().direct_space_state.intersect_shape(params, 1).is_empty()

## Returns [code]true[/code] if [member crouch_collision_shape]'s capsule is shorter than [member crouch_stand_height].
func is_partially_crouched() -> bool:
	if !crouch_collision_shape or !(crouch_collision_shape.shape is CapsuleShape3D):
		return false
	var capsule: CapsuleShape3D = crouch_collision_shape.shape as CapsuleShape3D
	return capsule.height < crouch_stand_height - 0.01

## Calculates the updated velocity from [param current_velocity] after [param delta] seconds using world-space [param move_direction] (expected length at most [code]1.0[/code]) and [param speed_multi], without mutating [member CharacterBody3D.velocity].
func calculate_velocity(current_velocity: Vector3, delta: float, move_direction: Vector3 = get_move_direction(), speed_multi: float = get_move_speed_multi()) -> Vector3:
	var result: Vector3 = current_velocity
	var is_actively_climbing: bool = climb_on and is_climbing
	if gravity_on and !(is_actively_climbing and !climb_apply_gravity):
		result += _get_effective_gravity() * delta
	if !move_on:
		return result
	
	var target_speed: float = move_speed * speed_multi
	if motion_mode == MOTION_MODE_FLOATING or is_actively_climbing:
		var accel_scale: float = 1.0 if is_actively_climbing or motion_mode == MOTION_MODE_FLOATING or is_on_floor() else move_air_control
		return _approach_velocity(result, move_direction * target_speed, move_direction.is_zero_approx(), delta, accel_scale)
	
	var up_dir: Vector3 = _get_up_dir()
	var vertical_vel: Vector3 = result.project(up_dir)
	var horizontal_dir: Vector3 = move_direction.slide(up_dir)
	if horizontal_dir.length() > 1.0:
		horizontal_dir = horizontal_dir.normalized()
	var air_scale: float = 1.0 if is_on_floor() else move_air_control
	var horizontal_vel: Vector3 = _approach_velocity(result - vertical_vel, horizontal_dir * target_speed, horizontal_dir.is_zero_approx(), delta, air_scale)
	return horizontal_vel + vertical_vel

## Rotates yaw on [code]self[/code] and clamped pitch on [member look_pivot] from [param relative_motion] in pixels.
func apply_look(relative_motion: Vector2) -> void:
	if !look_on: return
	rotate_y(-relative_motion.x * look_sensitivity.x)
	if look_pivot:
		look_pivot.rotate_x(-relative_motion.y * look_sensitivity.y)
		look_pivot.rotation.x = clampf(look_pivot.rotation.x, look_min_pitch, look_max_pitch)

## Updates [member AnimationPlayer.speed_scale] on [member bob_animation_player] based on grounded horizontal speed.
func simulate_bob() -> void:
	if !bob_animation_player: return
	if !bob_on or !move_on or !is_on_floor() or (climb_on and is_climbing):
		bob_animation_player.speed_scale = 0.0
	else:
		bob_animation_player.speed_scale = get_horizontal_speed() * bob_speed

## Updates [member is_crouching] and interpolates crouch collider, mesh, and head heights over [param delta] seconds.
func simulate_crouch(delta: float, wants_crouch: bool = get_wants_crouch()) -> void:
	if !crouch_on: return
	_ensure_unique_crouch_resources()
	
	var prev_crouching: bool = is_crouching
	if wants_crouch:
		is_crouching = true
	elif is_crouching and can_stand_up():
		is_crouching = false
	elif !is_crouching and is_partially_crouched() and !can_stand_up():
		is_crouching = true
	if is_crouching != prev_crouching:
		crouch_changed.emit(is_crouching)
	
	var target_height: float = crouch_height if is_crouching else crouch_stand_height
	var target_head_y: float = crouch_head_y if is_crouching else crouch_stand_head_y
	var weight: float = 1.0 if crouch_transition_speed <= 0.0 else 1.0 - exp(-crouch_transition_speed * maxf(delta, 0.0))
	if crouch_collision_shape and crouch_collision_shape.shape is CapsuleShape3D:
		var capsule: CapsuleShape3D = crouch_collision_shape.shape as CapsuleShape3D
		var clamped_height: float = maxf(target_height, capsule.radius * 2.0)
		capsule.height = lerpf(capsule.height, clamped_height, weight)
		crouch_collision_shape.position.y = capsule.height * 0.5
	if crouch_mesh_instance and crouch_mesh_instance.mesh is CapsuleMesh:
		var capsule_mesh: CapsuleMesh = crouch_mesh_instance.mesh as CapsuleMesh
		var clamped_mesh_height: float = maxf(target_height, capsule_mesh.radius * 2.0)
		capsule_mesh.height = lerpf(capsule_mesh.height, clamped_mesh_height, weight)
		crouch_mesh_instance.position.y = capsule_mesh.height * 0.5
	if crouch_head:
		crouch_head.position.y = lerpf(crouch_head.position.y, target_head_y, weight)

## Runs one simulation step using world-space [param move_direction] and [param speed_multi]: updates [member CharacterBody3D.velocity], handles queued/buffered jumps, calls [method CharacterBody3D.move_and_slide], attempts stair step-up, and refreshes floor timers.
func simulate_movement(delta: float, move_direction: Vector3 = get_move_direction(), speed_multi: float = get_move_speed_multi()) -> void:
	if simulation_mode != SimulationMode.MANUAL:
		simulate_crouch(delta)
	velocity = calculate_velocity(velocity, delta, move_direction, speed_multi)
	var just_jumped: bool = false
	if jump_on and (_jump_queued or jump_buffer_time_left > 0.0):
		_jump_queued = false
		just_jumped = jump()
	
	var up_dir: Vector3 = _get_up_dir()
	var was_on_floor: bool = is_on_floor()
	if was_on_floor and !just_jumped:
		_step_start_height = global_position.dot(up_dir)
		_is_stepping = false
	var pre_move_transform: Transform3D = global_transform
	var pre_move_velocity: Vector3 = velocity
	move_and_slide()
	if step_on and move_on and motion_mode == MOTION_MODE_GROUNDED and !just_jumped and !(climb_on and is_climbing):
		_try_step_up(delta, was_on_floor, pre_move_transform, pre_move_velocity)
	
	if is_on_floor():
		jump_air_jumps_left = jump_max_air_jumps
		jump_coyote_time_left = jump_coyote_time
		if jump_on and jump_buffer_time_left > 0.0:
			jump()
	else:
		jump_coyote_time_left = maxf(jump_coyote_time_left - delta, 0.0)
	jump_buffer_time_left = maxf(jump_buffer_time_left - delta, 0.0)
#endregion methods


#region virtual
## Virtual method executed when [method jump] succeeds. Consumes one air jump if not grounded and applies [method get_jump_speed] along [member CharacterBody3D.up_direction]. Override to replace or extend jump behavior.
func _jump_logic() -> void:
	if !is_on_floor() and jump_coyote_time_left <= 0.0:
		jump_air_jumps_left -= 1
	jump_coyote_time_left = 0.0
	jump_buffer_time_left = 0.0
	_jump_queued = false
	var up_dir: Vector3 = _get_up_dir()
	velocity = velocity.slide(up_dir) + up_dir * get_jump_speed()

func _ready() -> void:
	jump_air_jumps_left = jump_max_air_jumps
	if !Engine.is_editor_hint():
		_ensure_unique_crouch_resources()

func _validate_property(property: Dictionary) -> void:
	if property.name in [&"move_accel_time", &"move_decel_time", &"jump_height"]:
		property.usage &= ~PROPERTY_USAGE_STORAGE

func _property_can_revert(property: StringName) -> bool:
	return property in [&"move_accel_time", &"move_decel_time", &"jump_height"]

func _property_get_revert(property: StringName) -> Variant:
	match property:
		&"move_accel_time", &"move_decel_time":
			return 0.2 if move_accel_mode == MoveAccelMode.TIME else _rate_to_time(20.0)
		&"jump_height":
			if jump_strength_mode == JumpStrengthMode.HEIGHT:
				return 1.225
			var gravity_mag: float = _get_default_gravity_mag()
			return (4.9 * 4.9) / (2.0 * gravity_mag) if gravity_mag > 0.0 else 0.0
	return null

func _set(property: StringName, _value: Variant) -> bool:
	if property == &"motion_mode":
		_warn()
	return false

func _unhandled_input(event: InputEvent) -> void:
	if Engine.is_editor_hint() or !input_on or simulation_mode == SimulationMode.MANUAL: return
	if look_on and event is InputEventMouseMotion:
		if !look_require_captured_mouse or Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
			apply_look((event as InputEventMouseMotion).screen_relative)
	if jump_on and jump_action and event.is_action_pressed(jump_action):
		jump_pressed.emit()
		_jump_queued = true
		jump_buffer_time_left = jump_buffer_time

func _process(delta: float) -> void:
	if Engine.is_editor_hint() or simulation_mode == SimulationMode.MANUAL: return
	if simulation_mode == SimulationMode.PROCESS:
		simulate_movement(delta)
	simulate_bob()

func _physics_process(delta: float) -> void:
	if Engine.is_editor_hint(): return
	if simulation_mode == SimulationMode.PHYSICS_PROCESS:
		simulate_movement(delta)
	_physics_stepped = true

func _exit_tree() -> void:
	_physics_stepped = false

func _get_configuration_warnings() -> PackedStringArray:
	var warnings: PackedStringArray = []
	
	if move_on:
		if motion_mode == MOTION_MODE_FLOATING and !move_left and !move_right and !move_forward and !move_back and !move_up and !move_down:
			warnings.append("Move is on, but all move actions are empty.")
		elif motion_mode == MOTION_MODE_GROUNDED:
			if !move_left and !move_right and !move_forward and !move_back:
				warnings.append("Move is on, but all move actions are empty.")
			if move_up or move_down:
				warnings.append("Motion mode is Grounded, so move_up and move_down are ignored.")
		if move_speed_on and !move_faster and !move_slower:
			warnings.append("Move speed modifiers are on, but both modifier actions are empty.")
	
	if gravity_on and motion_mode == MOTION_MODE_FLOATING:
		warnings.append("Gravity is on while motion_mode is floating.")
	
	if jump_on:
		if motion_mode == MOTION_MODE_FLOATING:
			warnings.append("Jump is on while motion_mode is floating.")
		if !jump_action:
			warnings.append("Jump is on, but jump_action is empty.")
		if jump_strength_mode == JumpStrengthMode.HEIGHT and (!gravity_on or is_zero_approx(gravity_multiplier)):
			warnings.append("Jump height mode requires gravity_on and a positive gravity_multiplier.")
	
	if crouch_on:
		if !crouch_action:
			warnings.append("Crouch is on, but crouch_action is empty.")
		if crouch_collision_shape and !(crouch_collision_shape.shape is CapsuleShape3D):
			warnings.append("crouch_collision_shape must use a CapsuleShape3D.")
	
	if bob_on and !bob_animation_player:
		warnings.append("Bob is on, but bob_animation_player is null.")
	
	if look_on and !look_pivot:
		warnings.append("Look is on, but look_pivot is null.")
	
	return warnings
#endregion virtual


#region internal
func _warn() -> void:
	if Engine.is_editor_hint(): update_configuration_warnings()

func _get_up_dir() -> Vector3:
	return up_direction.normalized() if !up_direction.is_zero_approx() else Vector3.UP

func _approach_velocity(current: Vector3, target: Vector3, is_decelerating: bool, delta: float, accel_scale: float = 1.0) -> Vector3:
	if !move_accel_on: return target
	var base_rate: float = move_deceleration if is_decelerating else move_acceleration
	if is_inf(base_rate):
		return target if accel_scale > 0.0 else current
	if delta <= 0.0: return current
	return current.move_toward(target, base_rate * accel_scale * delta)

func _rate_to_time(rate: float) -> float:
	if rate <= 0.0:
		return INF if move_speed > 0.0 else 0.0
	return move_speed / rate

func _time_to_rate(time: float) -> float:
	return INF if time <= 0.0 else move_speed / time

func _get_default_gravity_mag() -> float:
	return Physics.get_default_gravity_3d().length() * gravity_multiplier

func _get_effective_gravity() -> Vector3:
	if !Engine.is_editor_hint() and is_inside_tree() and _physics_stepped:
		return get_gravity() * gravity_multiplier
	return Physics.get_default_gravity_3d() * gravity_multiplier

func _ensure_unique_crouch_resources() -> void:
	if Engine.is_editor_hint(): return
	if crouch_collision_shape and crouch_collision_shape.shape is CapsuleShape3D and crouch_collision_shape.shape != _unique_crouch_shape:
		_unique_crouch_shape = crouch_collision_shape.shape.duplicate() as CapsuleShape3D
		crouch_collision_shape.shape = _unique_crouch_shape
	if crouch_mesh_instance and crouch_mesh_instance.mesh is CapsuleMesh and crouch_mesh_instance.mesh != _unique_crouch_mesh:
		_unique_crouch_mesh = crouch_mesh_instance.mesh.duplicate() as CapsuleMesh
		crouch_mesh_instance.mesh = _unique_crouch_mesh

func _try_step_up(delta: float, was_on_floor: bool, pre_move_transform: Transform3D, pre_move_velocity: Vector3) -> void:
	var up_dir: Vector3 = _get_up_dir()
	if !was_on_floor and !_is_stepping: return
	if pre_move_velocity.dot(up_dir) > 0.01 and !_is_stepping: return
	
	var horiz_vel: Vector3 = pre_move_velocity.slide(up_dir)
	var horiz_motion: Vector3 = horiz_vel * delta
	if horiz_motion.length_squared() <= 0.000001:
		_is_stepping = false
		return
	var actual_horiz: Vector3 = (global_position - pre_move_transform.origin).slide(up_dir)
	if actual_horiz.length_squared() >= horiz_motion.length_squared() - 0.000001:
		_is_stepping = false
		return
	
	var max_target_height: float = _step_start_height + step_max_height
	var up_allowance: float = max_target_height - pre_move_transform.origin.dot(up_dir)
	if up_allowance <= 0.005:
		_is_stepping = false
		return
	
	var up_col := KinematicCollision3D.new()
	var hit_ceiling: bool = test_move(pre_move_transform, up_dir * up_allowance, up_col)
	var up_dist: float = up_col.get_travel().dot(up_dir) if hit_ceiling else up_allowance
	if up_dist <= 0.005:
		_is_stepping = false
		return
	
	var step_transform: Transform3D = pre_move_transform
	step_transform.origin += up_dir * up_dist
	var fwd_col := KinematicCollision3D.new()
	var fwd_hit: bool = test_move(step_transform, horiz_motion, fwd_col)
	var fwd_travel: Vector3 = fwd_col.get_travel() if fwd_hit else horiz_motion
	if fwd_hit:
		var flat_normal: Vector3 = fwd_col.get_normal().slide(up_dir)
		if flat_normal.length_squared() > 0.0001:
			var slid_rem: Vector3 = fwd_col.get_remainder().slide(up_dir).slide(flat_normal.normalized())
			if slid_rem.length_squared() > 0.000001:
				var slide_xform: Transform3D = step_transform
				slide_xform.origin += fwd_travel
				var slide_col := KinematicCollision3D.new()
				var slide_hit: bool = test_move(slide_xform, slid_rem, slide_col)
				fwd_travel += slide_col.get_travel() if slide_hit else slid_rem
	
	var stepped_horiz: Vector3 = fwd_travel.slide(up_dir)
	if stepped_horiz.length_squared() <= actual_horiz.length_squared() + 0.000001:
		_is_stepping = false
		return
	
	var probe_dir: Vector3 = stepped_horiz.normalized()
	var probe_motion: Vector3 = probe_dir * maxf(stepped_horiz.length(), step_probe_distance)
	var probe_fwd_col := KinematicCollision3D.new()
	var probe_fwd_hit: bool = test_move(step_transform, probe_motion, probe_fwd_col)
	var probe_fwd_travel: Vector3 = probe_fwd_col.get_travel() if probe_fwd_hit else probe_motion
	var probe_down_xform: Transform3D = step_transform
	probe_down_xform.origin += probe_fwd_travel
	var probe_down_col := KinematicCollision3D.new()
	var probe_down_hit: bool = test_move(probe_down_xform, -up_dir * (up_dist + 0.05), probe_down_col)
	if !probe_down_hit or probe_down_col.get_normal().dot(up_dir) < step_min_normal_y:
		_is_stepping = false
		return
	
	var drop_xform: Transform3D = step_transform
	drop_xform.origin += stepped_horiz
	var down_col := KinematicCollision3D.new()
	var down_hit: bool = test_move(drop_xform, -up_dir * up_dist, down_col)
	var down_travel: Vector3 = down_col.get_travel() if down_hit else -up_dir * up_dist
	var final_origin: Vector3 = drop_xform.origin + down_travel
	if final_origin.dot(up_dir) <= pre_move_transform.origin.dot(up_dir) + 0.001:
		_is_stepping = false
		return
	
	global_position = final_origin
	velocity = horiz_vel
	_is_stepping = !(down_hit and down_col.get_normal().dot(up_dir) >= step_min_normal_y)
#endregion internal
