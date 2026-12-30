# IDEAS:
# - hide move_up/move_down exports when motion_mode is GROUNDED, may also do for 3D if applicable
# - extract code common with 3D character and 2D camera
# - think what happens if this character gets stunned or placed in a 0-g environment?, may also do for 3D if applicable

## A 2D character that can be controlled by input actions.
##
## Supports both top-down ([constant CharacterBody2D.MOTION_MODE_FLOATING]) and platformer ([constant CharacterBody2D.MOTION_MODE_GROUNDED]) movement, optional acceleration, speed modifiers, gravity, and jumping.
##[br]Each feature is toggleable in the inspector and in code.
##[br][br][note]This assumes that the [Helper] and [Physics] classes exist.[/note]

@tool
class_name ShortCharacter2D extends CharacterBody2D


#region signals
## Emitted when [member jump_action] is pressed, even if [method can_jump] returns [code]false[/code].
signal jump_pressed()

## Emitted when [method jump] actually executes.
signal jumped()
#endregion signals


#region enums
## Controls when movement simulation runs automatically.
enum SimulationMode {
	## Simulates inside [method Node._physics_process]. Recommended for [CharacterBody2D].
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
	## Uses [member jump_velocity] directly in [code]pixels/second[/code].
	VELOCITY,
}
#endregion enums


#region variables
## Controls when movement simulation and [method CharacterBody2D.move_and_slide] run.
@export var simulation_mode: SimulationMode = SimulationMode.PHYSICS_PROCESS

## Master runtime input gate. When [code]false[/code], player input actions are ignored even when features are on.
@export var input_on: bool = true

@export_group("Move", "move_")

## Enables moving the character via input actions.
@export_custom(PROPERTY_HINT_GROUP_ENABLE, "") var move_on: bool = false:
	set(value): move_on = value; _warn()

## Movement speed in [code]pixels/second[/code]. Can't be negative.
@export_custom(PROPERTY_HINT_NONE, "suffix:px/s") var move_speed: float = 300.0: set = set_move_speed

## Action for moving left.
@export_custom(PROPERTY_HINT_INPUT_NAME, "") var move_left: StringName = &"":
	set(value): move_left = value; _warn()

## Action for moving right.
@export_custom(PROPERTY_HINT_INPUT_NAME, "") var move_right: StringName = &"":
	set(value): move_right = value; _warn()

## Action for moving up. Ignored when [member CharacterBody2D.motion_mode] is [constant CharacterBody2D.MOTION_MODE_GROUNDED].
@export_custom(PROPERTY_HINT_INPUT_NAME, "") var move_up: StringName = &"":
	set(value): move_up = value; _warn()

## Action for moving down. Ignored when [member CharacterBody2D.motion_mode] is [constant CharacterBody2D.MOTION_MODE_GROUNDED].
@export_custom(PROPERTY_HINT_INPUT_NAME, "") var move_down: StringName = &"":
	set(value): move_down = value; _warn()

@export_subgroup("Acceleration", "move_")

## Enables gradual acceleration and deceleration instead of instant velocity changes.
@export_custom(PROPERTY_HINT_GROUP_ENABLE, "") var move_accel_on: bool = false

## Determines whether acceleration rates or accel/decel times remain fixed when [member move_speed] changes.
@export var move_accel_mode: MoveAccelMode = MoveAccelMode.ACCELERATION

## Acceleration in [code]pixels/second^2[/code] when moving. Can't be negative.
@export_custom(PROPERTY_HINT_NONE, "suffix:px/s²") var move_acceleration: float = 1500.0:
	set(value): move_acceleration = maxf(value, 0.0)

## Deceleration in [code]pixels/second^2[/code] when no move input is held. Can't be negative.
@export_custom(PROPERTY_HINT_NONE, "suffix:px/s²") var move_deceleration: float = 1500.0:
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

@export_group("Gravity", "gravity_")

## Enables applying [method PhysicsBody2D.get_gravity] to [member CharacterBody2D.velocity].
@export_custom(PROPERTY_HINT_GROUP_ENABLE, "") var gravity_on: bool = false:
	set(value): gravity_on = value; _warn()

## Multiplier applied to [method PhysicsBody2D.get_gravity]. Can't be negative.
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

## Direct launch speed in [code]pixels/second[/code]. Can't be negative.
@export_custom(PROPERTY_HINT_NONE, "suffix:px/s") var jump_velocity: float = 420.0:
	set(value): jump_velocity = maxf(value, 0.0)

## Desired jump peak height in [code]pixels[/code] under project gravity. Derived from [member jump_velocity]. Not stored in saved scenes.
@export_custom(PROPERTY_HINT_NONE, "suffix:px") var jump_height: float: get = get_jump_height, set = set_jump_height

## Maximum number of mid-air jumps allowed after leaving the floor. Reset when [method CharacterBody2D.is_on_floor] is [code]true[/code]. Can't be negative.
@export var jump_max_air_jumps: int = 0: set = set_jump_max_air_jumps

## Grace period in [code]seconds[/code] after leaving the floor during which a grounded jump is still allowed. Can't be negative.
@export_custom(PROPERTY_HINT_NONE, "suffix:sec") var jump_coyote_time: float = 0.0:
	set(value): jump_coyote_time = maxf(value, 0.0)

## Duration in [code]seconds[/code] a jump input pressed before landing stays buffered and triggers on touchdown. Can't be negative.
@export_custom(PROPERTY_HINT_NONE, "suffix:sec") var jump_buffer_time: float = 0.0:
	set(value): jump_buffer_time = maxf(value, 0.0)

## Remaining mid-air jumps. Reset to [member jump_max_air_jumps] when grounded.
var jump_air_jumps_left: int = 0:
	set(value): jump_air_jumps_left = clampi(value, 0, jump_max_air_jumps)

## Remaining coyote jump grace time in [code]seconds[/code].
var jump_coyote_time_left: float = 0.0

## Remaining buffered jump time in [code]seconds[/code].
var jump_buffer_time_left: float = 0.0

var _jump_queued: bool = false
var _physics_stepped: bool = false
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
#endregion setters


#region getters
func get_jump_height() -> float:
	var gravity_mag: float = _get_default_gravity_mag()
	return (jump_velocity * jump_velocity) / (2.0 * gravity_mag) if gravity_mag > 0.0 else 0.0

## Calculates desired world-space movement vector normalized to length at most [code]1.0[/code].
func get_move_direction() -> Vector2:
	if !input_on: return Vector2.ZERO
	var x: float = Helper.get_input_axis(move_left, move_right)
	if motion_mode == MOTION_MODE_FLOATING:
		return Vector2(x, Helper.get_input_axis(move_up, move_down)).limit_length(1.0)
	var up_dir: Vector2 = _get_up_dir()
	var right: Vector2 = Vector2(-up_dir.y, up_dir.x)
	return right * clampf(x, -1.0, 1.0)

## Calculates desired movement speed multiplier.
func get_move_speed_multi() -> float:
	var result: float = 1.0
	if !move_speed_on or !input_on: return result
	if InputMap.has_action(move_faster) and Input.is_action_pressed(move_faster): result *= move_speed_fast
	if InputMap.has_action(move_slower) and Input.is_action_pressed(move_slower): result *= move_speed_slow
	return result

## Returns the launch speed in [code]pixels/second[/code] based on [member jump_strength_mode].
func get_jump_speed() -> float:
	if jump_strength_mode == JumpStrengthMode.VELOCITY:
		return jump_velocity
	var gravity_mag: float = _get_effective_gravity().length()
	return sqrt(2.0 * gravity_mag * jump_height) if gravity_mag > 0.0 else 0.0
#endregion getters


#region methods
## Returns [code]true[/code] if the character is currently allowed to jump. Override to customize jump conditions.
func can_jump() -> bool:
	return is_on_floor() or jump_air_jumps_left > 0 or jump_coyote_time_left > 0.0

## Attempts to jump if [method can_jump] returns [code]true[/code]. Returns [code]true[/code] if the jump executed.
func jump() -> bool:
	if !can_jump(): return false
	_jump_logic()
	jumped.emit()
	return true

## Calculates the updated velocity from [param current_velocity] after [param delta] seconds using [param move_direction] (expected length at most [code]1.0[/code]) and [param speed_multi], without mutating [member CharacterBody2D.velocity].
func calculate_velocity(current_velocity: Vector2, delta: float, move_direction: Vector2 = get_move_direction(), speed_multi: float = get_move_speed_multi()) -> Vector2:
	var result: Vector2 = current_velocity
	if gravity_on:
		result += _get_effective_gravity() * delta
	if !move_on:
		return result
	
	var target_speed: float = move_speed * speed_multi
	if motion_mode == MOTION_MODE_FLOATING:
		return _approach_velocity(result, move_direction * target_speed, move_direction.is_zero_approx(), delta)
	
	var up_dir: Vector2 = _get_up_dir()
	var vertical_vel: Vector2 = result.project(up_dir)
	var horizontal_dir: Vector2 = move_direction.slide(up_dir)
	if horizontal_dir.length() > 1.0:
		horizontal_dir = horizontal_dir.normalized()
	var horizontal_vel: Vector2 = _approach_velocity(result - vertical_vel, horizontal_dir * target_speed, horizontal_dir.is_zero_approx(), delta)
	return horizontal_vel + vertical_vel

## Runs one simulation step using [param move_direction] and [param speed_multi]: updates [member CharacterBody2D.velocity], handles queued/buffered jumps, calls [method CharacterBody2D.move_and_slide], and refreshes floor timers.
func simulate_movement(delta: float, move_direction: Vector2 = get_move_direction(), speed_multi: float = get_move_speed_multi()) -> void:
	velocity = calculate_velocity(velocity, delta, move_direction, speed_multi)
	if jump_on and (_jump_queued or jump_buffer_time_left > 0.0):
		_jump_queued = false
		jump()
	move_and_slide()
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
## Virtual method executed when [method jump] succeeds. Consumes one air jump if not grounded and applies [method get_jump_speed] along [member CharacterBody2D.up_direction]. Override to replace or extend jump behavior.
func _jump_logic() -> void:
	if !is_on_floor() and jump_coyote_time_left <= 0.0:
		jump_air_jumps_left -= 1
	jump_coyote_time_left = 0.0
	jump_buffer_time_left = 0.0
	_jump_queued = false
	var up_dir: Vector2 = _get_up_dir()
	velocity = velocity.slide(up_dir) + up_dir * get_jump_speed()

func _ready() -> void:
	jump_air_jumps_left = jump_max_air_jumps

func _validate_property(property: Dictionary) -> void:
	if property.name in [&"move_accel_time", &"move_decel_time", &"jump_height"]:
		property.usage &= ~PROPERTY_USAGE_STORAGE

func _property_can_revert(property: StringName) -> bool:
	return property in [&"move_accel_time", &"move_decel_time", &"jump_height"]

func _property_get_revert(property: StringName) -> Variant:
	match property:
		&"move_accel_time", &"move_decel_time":
			return 0.2 if move_accel_mode == MoveAccelMode.TIME else _rate_to_time(1500.0)
		&"jump_height":
			if jump_strength_mode == JumpStrengthMode.HEIGHT:
				return 90.0
			var gravity_mag: float = _get_default_gravity_mag()
			return (420.0 * 420.0) / (2.0 * gravity_mag) if gravity_mag > 0.0 else 0.0
	return null

func _set(property: StringName, _value: Variant) -> bool:
	if property == &"motion_mode":
		_warn()
	return false

func _unhandled_input(event: InputEvent) -> void:
	if Engine.is_editor_hint() or !input_on or simulation_mode == SimulationMode.MANUAL: return
	if jump_on and InputMap.has_action(jump_action) and event.is_action_pressed(jump_action):
		jump_pressed.emit()
		_jump_queued = true
		jump_buffer_time_left = jump_buffer_time

func _process(delta: float) -> void:
	if Engine.is_editor_hint() or simulation_mode != SimulationMode.PROCESS: return
	simulate_movement(delta)

func _physics_process(delta: float) -> void:
	if Engine.is_editor_hint(): return
	if simulation_mode == SimulationMode.PHYSICS_PROCESS:
		simulate_movement(delta)
	_physics_stepped = true

func _exit_tree() -> void:
	_physics_stepped = false

func _get_configuration_warnings() -> PackedStringArray:
	var warnings: PackedStringArray
	
	if move_on:
		if motion_mode == MOTION_MODE_FLOATING and !move_left and !move_right and !move_up and !move_down:
			warnings.append("Move is on, but all move actions are empty.")
		elif motion_mode == MOTION_MODE_GROUNDED:
			if !move_left and !move_right:
				warnings.append("Move is on, but move_left and move_right are empty.")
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
	
	return warnings
#endregion virtual


#region internal
func _warn() -> void:
	if Engine.is_editor_hint(): update_configuration_warnings()

func _approach_velocity(current: Vector2, target: Vector2, is_decelerating: bool, delta: float) -> Vector2:
	if !move_accel_on: return target
	var rate: float = move_deceleration if is_decelerating else move_acceleration
	if is_inf(rate): return target
	if delta <= 0.0: return current
	return current.move_toward(target, rate * delta)

func _rate_to_time(rate: float) -> float:
	if rate <= 0.0:
		return INF if move_speed > 0.0 else 0.0
	return move_speed / rate

func _time_to_rate(time: float) -> float:
	return INF if time <= 0.0 else move_speed / time

func _get_default_gravity_mag() -> float:
	return Physics.get_default_gravity_2d().length() * gravity_multiplier

func _get_effective_gravity() -> Vector2:
	if !Engine.is_editor_hint() and is_inside_tree() and _physics_stepped:
		return get_gravity() * gravity_multiplier
	return Physics.get_default_gravity_2d() * gravity_multiplier

func _get_up_dir() -> Vector2:
	return up_direction.normalized() if !up_direction.is_zero_approx() else Vector2.UP
#endregion internal
