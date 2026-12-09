# IDEAS:
# - coyote time
# - jump buffer

## A 2D character that can be controlled by input actions.
##
## Supports both top-down ([constant CharacterBody2D.MOTION_MODE_FLOATING]) and platformer ([constant CharacterBody2D.MOTION_MODE_GROUNDED]) movement, optional acceleration, speed modifiers, gravity, and jumping.
##[br]Each feature is toggleable in the inspector and in code.
##[br][br][b]Note:[/b] This assumes that the [Physics] class exists.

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
	## Uses [member move_acceleration] and [member move_deceleration] in [code]pixels/second^2[/code].
	ACCELERATION,
	## Uses [member move_accel_time] and [member move_decel_time] in [code]seconds[/code] to reach or stop from [member move_speed].
	TIME,
}

## Controls how jump strength is configured.
enum JumpStrengthMode {
	## Uses [member jump_height] in [code]pixels[/code] and gravity to compute launch speed.
	HEIGHT,
	## Uses [member jump_velocity] directly in [code]pixels/second[/code].
	VELOCITY,
}
#endregion enums


#region variables
## Controls when movement simulation and [method CharacterBody2D.move_and_slide] run.
@export var simulation_mode: SimulationMode = SimulationMode.PHYSICS_PROCESS

@export_group("Move", "move_")

## Enables moving the character via input actions.
@export_custom(PROPERTY_HINT_GROUP_ENABLE, "") var move_on: bool = false: set = set_move_on

## Movement speed in [code]pixels/second[/code]. Can't be negative.
@export_custom(PROPERTY_HINT_NONE, "suffix:px/s") var move_speed: float = 300.0: set = set_move_speed

## Action for moving left.
@export_custom(PROPERTY_HINT_INPUT_NAME, "") var move_left: StringName = &"": set = set_move_left

## Action for moving right.
@export_custom(PROPERTY_HINT_INPUT_NAME, "") var move_right: StringName = &"": set = set_move_right

## Action for moving up. Ignored when [member CharacterBody2D.motion_mode] is [constant CharacterBody2D.MOTION_MODE_GROUNDED].
@export_custom(PROPERTY_HINT_INPUT_NAME, "") var move_up: StringName = &"": set = set_move_up

## Action for moving down. Ignored when [member CharacterBody2D.motion_mode] is [constant CharacterBody2D.MOTION_MODE_GROUNDED].
@export_custom(PROPERTY_HINT_INPUT_NAME, "") var move_down: StringName = &"": set = set_move_down

@export_subgroup("Acceleration", "move_")

## Enables gradual acceleration and deceleration instead of instant velocity changes.
@export_custom(PROPERTY_HINT_GROUP_ENABLE, "") var move_accel_on: bool = false

## Determines which acceleration values remain fixed when [member move_speed] changes.
@export var move_accel_mode: MoveAccelMode = MoveAccelMode.ACCELERATION

## Acceleration in [code]pixels/second^2[/code] when moving. Synchronized with [member move_accel_time]. Can't be negative.
@export_custom(PROPERTY_HINT_NONE, "suffix:px/s²") var move_acceleration: float = 1500.0: set = set_move_acceleration

## Deceleration in [code]pixels/second^2[/code] when no move input is held. Synchronized with [member move_decel_time]. Can't be negative.
@export_custom(PROPERTY_HINT_NONE, "suffix:px/s²") var move_deceleration: float = 1500.0: set = set_move_deceleration

## Time in [code]seconds[/code] to reach [member move_speed] from rest. Synchronized with [member move_acceleration]. Can't be negative.
@export_custom(PROPERTY_HINT_NONE, "suffix:sec") var move_accel_time: float = 0.2: set = set_move_accel_time

## Time in [code]seconds[/code] to stop from [member move_speed]. Synchronized with [member move_deceleration]. Can't be negative.
@export_custom(PROPERTY_HINT_NONE, "suffix:sec") var move_decel_time: float = 0.2: set = set_move_decel_time

@export_subgroup("Speed Modifiers", "move_")

## Enables move speed modifiers via input actions.
@export_custom(PROPERTY_HINT_GROUP_ENABLE, "") var move_speed_on: bool = false: set = set_move_speed_on

## Action for moving faster.
@export_custom(PROPERTY_HINT_INPUT_NAME, "") var move_faster: StringName = &"": set = set_move_faster

## Action for moving slower.
@export_custom(PROPERTY_HINT_INPUT_NAME, "") var move_slower: StringName = &"": set = set_move_slower

## Move speed multiplier when moving faster.
@export_custom(PROPERTY_HINT_NONE, "suffix:x") var move_speed_fast: float = 1.5

## Move speed multiplier when moving slower.
@export_custom(PROPERTY_HINT_NONE, "suffix:x") var move_speed_slow: float = 0.5

@export_group("Gravity", "gravity_")

## Enables applying [method PhysicsBody2D.get_gravity] to [member CharacterBody2D.velocity].
@export_custom(PROPERTY_HINT_GROUP_ENABLE, "") var gravity_on: bool = false: set = set_gravity_on

## Multiplier applied to [method PhysicsBody2D.get_gravity]. Can't be negative.
@export_custom(PROPERTY_HINT_NONE, "suffix:x") var gravity_multiplier: float = 1.0: set = set_gravity_multiplier

@export_group("Jump", "jump_")

## Enables jumping via [member jump_action]. Calling [method jump] manually still works when [code]false[/code].
@export_custom(PROPERTY_HINT_GROUP_ENABLE, "") var jump_on: bool = false: set = set_jump_on

## Input action for jumping.
@export_custom(PROPERTY_HINT_INPUT_NAME, "") var jump_action: StringName = &"": set = set_jump_action

## Determines whether [member jump_height] or [member jump_velocity] remains fixed when gravity changes, and which defines launch speed.
@export var jump_strength_mode: JumpStrengthMode = JumpStrengthMode.HEIGHT: set = set_jump_strength_mode

## Desired jump peak height in [code]pixels[/code]. Synchronized with [member jump_velocity]. Can't be negative.
@export_custom(PROPERTY_HINT_NONE, "suffix:px") var jump_height: float = 90.0: set = set_jump_height

## Direct launch speed in [code]pixels/second[/code]. Synchronized with [member jump_height]. Can't be negative.
@export_custom(PROPERTY_HINT_NONE, "suffix:px/s") var jump_velocity: float = 420.0: set = set_jump_velocity

## Maximum number of mid-air jumps allowed after leaving the floor. Reset when [method CharacterBody2D.is_on_floor] is [code]true[/code]. Can't be negative.
@export var jump_max_air_jumps: int = 0: set = set_jump_max_air_jumps

## Grace period in [code]seconds[/code] after leaving the floor during which a grounded jump is still allowed. Can't be negative.
@export_custom(PROPERTY_HINT_NONE, "suffix:sec") var jump_coyote_time: float = 0.0: set = set_jump_coyote_time

## Duration in [code]seconds[/code] a jump input pressed before landing stays buffered and triggers on touchdown. Can't be negative.
@export_custom(PROPERTY_HINT_NONE, "suffix:sec") var jump_buffer_time: float = 0.0: set = set_jump_buffer_time

## Remaining mid-air jumps. Reset to [member jump_max_air_jumps] when grounded.
var jump_air_jumps_left: int = 0: set = set_jump_air_jumps_left

## Remaining coyote jump grace time in [code]seconds[/code].
var jump_coyote_time_left: float = 0.0

## Remaining buffered jump time in [code]seconds[/code].
var jump_buffer_time_left: float = 0.0

var _jump_queued: bool = false
var _is_syncing: bool = false
var _physics_stepped: bool = false
#endregion variables


#region setters
func set_move_on(value: bool) -> void:
	move_on = value
	if Engine.is_editor_hint(): update_configuration_warnings()

func set_move_speed(value: float) -> void:
	move_speed = maxf(value, 0.0)
	if _is_syncing: return
	_is_syncing = true
	if move_accel_mode == MoveAccelMode.ACCELERATION:
		move_accel_time = _rate_to_time(move_acceleration)
		move_decel_time = _rate_to_time(move_deceleration)
	else: # MoveAccelMode.TIME
		move_acceleration = _time_to_rate(move_accel_time)
		move_deceleration = _time_to_rate(move_decel_time)
	_is_syncing = false

func set_move_left(value: StringName) -> void:
	move_left = value
	if Engine.is_editor_hint(): update_configuration_warnings()

func set_move_right(value: StringName) -> void:
	move_right = value
	if Engine.is_editor_hint(): update_configuration_warnings()

func set_move_up(value: StringName) -> void:
	move_up = value
	if Engine.is_editor_hint(): update_configuration_warnings()

func set_move_down(value: StringName) -> void:
	move_down = value
	if Engine.is_editor_hint(): update_configuration_warnings()

func set_move_acceleration(value: float) -> void:
	move_acceleration = maxf(value, 0.0)
	if _is_syncing: return
	_is_syncing = true
	move_accel_time = _rate_to_time(move_acceleration)
	_is_syncing = false

func set_move_deceleration(value: float) -> void:
	move_deceleration = maxf(value, 0.0)
	if _is_syncing: return
	_is_syncing = true
	move_decel_time = _rate_to_time(move_deceleration)
	_is_syncing = false

func set_move_accel_time(value: float) -> void:
	move_accel_time = maxf(value, 0.0)
	if _is_syncing: return
	_is_syncing = true
	move_acceleration = _time_to_rate(move_accel_time)
	_is_syncing = false

func set_move_decel_time(value: float) -> void:
	move_decel_time = maxf(value, 0.0)
	if _is_syncing: return
	_is_syncing = true
	move_deceleration = _time_to_rate(move_decel_time)
	_is_syncing = false

func set_move_speed_on(value: bool) -> void:
	move_speed_on = value
	if Engine.is_editor_hint(): update_configuration_warnings()

func set_move_faster(value: StringName) -> void:
	move_faster = value
	if Engine.is_editor_hint(): update_configuration_warnings()

func set_move_slower(value: StringName) -> void:
	move_slower = value
	if Engine.is_editor_hint(): update_configuration_warnings()

func set_gravity_on(value: bool) -> void:
	gravity_on = value
	if Engine.is_editor_hint(): update_configuration_warnings()

func set_gravity_multiplier(value: float) -> void:
	gravity_multiplier = maxf(value, 0.0)
	if !_is_syncing:
		_is_syncing = true
		if jump_strength_mode == JumpStrengthMode.HEIGHT:
			_sync_jump_velocity_from_height()
		else: # JumpStrengthMode.VELOCITY
			_sync_jump_height_from_velocity()
		_is_syncing = false
	if Engine.is_editor_hint(): update_configuration_warnings()

func set_jump_on(value: bool) -> void:
	jump_on = value
	if Engine.is_editor_hint(): update_configuration_warnings()

func set_jump_action(value: StringName) -> void:
	jump_action = value
	if Engine.is_editor_hint(): update_configuration_warnings()

func set_jump_strength_mode(value: JumpStrengthMode) -> void:
	jump_strength_mode = value
	if Engine.is_editor_hint(): update_configuration_warnings()

func set_jump_height(value: float) -> void:
	jump_height = maxf(value, 0.0)
	if _is_syncing: return
	_is_syncing = true
	_sync_jump_velocity_from_height()
	_is_syncing = false

func set_jump_velocity(value: float) -> void:
	jump_velocity = maxf(value, 0.0)
	if _is_syncing: return
	_is_syncing = true
	_sync_jump_height_from_velocity()
	_is_syncing = false

func set_jump_max_air_jumps(value: int) -> void:
	var old_max: int = jump_max_air_jumps
	jump_max_air_jumps = maxi(value, 0)
	if !is_node_ready() or is_on_floor() or jump_air_jumps_left == old_max:
		jump_air_jumps_left = jump_max_air_jumps
	else:
		jump_air_jumps_left = mini(jump_air_jumps_left, jump_max_air_jumps)

func set_jump_coyote_time(value: float) -> void:
	jump_coyote_time = maxf(value, 0.0)

func set_jump_buffer_time(value: float) -> void:
	jump_buffer_time = maxf(value, 0.0)

func set_jump_air_jumps_left(value: int) -> void:
	jump_air_jumps_left = clampi(value, 0, jump_max_air_jumps)
#endregion setters


#region getters
## Calculates desired movement vector normalized to length [code]1.0[/code].
func get_move_direction() -> Vector2:
	var result: Vector2 = Vector2.ZERO
	if move_left: result += Vector2.LEFT * Input.get_action_strength(move_left)
	if move_right: result += Vector2.RIGHT * Input.get_action_strength(move_right)
	if motion_mode == MOTION_MODE_FLOATING:
		if move_up: result += Vector2.UP * Input.get_action_strength(move_up)
		if move_down: result += Vector2.DOWN * Input.get_action_strength(move_down)
	if result.length() > 1.0:
		result = result.normalized()
	return result

## Calculates desired movement speed multiplier.
func get_move_speed_multi() -> float:
	var result: float = 1.0
	if move_speed_on:
		if move_faster and Input.is_action_pressed(move_faster):
			result *= move_speed_fast
		if move_slower and Input.is_action_pressed(move_slower):
			result *= move_speed_slow
	return result

## Returns the launch speed in [code]pixels/second[/code] based on [member jump_strength_mode].
func get_jump_speed() -> float:
	if jump_strength_mode == JumpStrengthMode.VELOCITY:
		return jump_velocity
	var gravity_mag: float = _get_effective_gravity().length()
	if gravity_mag <= 0.0:
		return 0.0
	return sqrt(2.0 * gravity_mag * jump_height)
#endregion getters


#region methods
## Returns [code]true[/code] if the character is currently allowed to jump. Override to customize jump conditions.
func can_jump() -> bool:
	return is_on_floor() or jump_air_jumps_left > 0 or jump_coyote_time_left > 0.0

## Attempts to jump if [method can_jump] returns [code]true[/code]. Returns [code]true[/code] if the jump executed.
func jump() -> bool:
	if !can_jump():
		return false
	_jump_logic()
	jumped.emit()
	return true

## Calculates the updated velocity from [param current_velocity] after [param delta] seconds using [param move_direction] (expected length at most [code]1.0[/code]) and [param speed_multi], without mutating [member CharacterBody2D.velocity].
func calculate_velocity(current_velocity: Vector2, delta: float, move_direction: Vector2 = get_move_direction(), speed_multi: float = get_move_speed_multi()) -> Vector2:
	var result: Vector2 = current_velocity
	
	if gravity_on:
		result += _get_effective_gravity() * delta
	
	if move_on:
		var target_speed: float = move_speed * speed_multi
		if motion_mode == MOTION_MODE_FLOATING:
			var target_vel: Vector2 = move_direction * target_speed
			result = _approach_velocity(result, target_vel, move_direction.is_zero_approx(), delta)
		else: # MOTION_MODE_GROUNDED
			var vertical_vel: Vector2 = result.project(up_direction)
			var horizontal_vel: Vector2 = result - vertical_vel
			var right: Vector2 = Vector2(-up_direction.y, up_direction.x)
			var target_horizontal: Vector2 = right * move_direction.x * target_speed
			horizontal_vel = _approach_velocity(horizontal_vel, target_horizontal, is_zero_approx(move_direction.x), delta)
			result = horizontal_vel + vertical_vel
	
	return result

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
	velocity = velocity.slide(up_direction) + up_direction * get_jump_speed()

func _ready() -> void:
	jump_air_jumps_left = jump_max_air_jumps

func _set(property: StringName, _value: Variant) -> bool:
	if !Engine.is_editor_hint(): return false
	if property == &"motion_mode":
		update_configuration_warnings()
	return false

func _unhandled_input(event: InputEvent) -> void:
	if Engine.is_editor_hint() or simulation_mode == SimulationMode.MANUAL: return
	if jump_on and jump_action and event.is_action_pressed(jump_action):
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
	var warnings: PackedStringArray = []
	
	if move_on:
		if motion_mode == MOTION_MODE_FLOATING:
			if move_left == &"" and move_right == &"" and move_up == &"" and move_down == &"":
				warnings.append("Move is on, but all move actions are empty.")
		else: # MOTION_MODE_GROUNDED
			if move_left == &"" and move_right == &"":
				warnings.append("Move is on, but move_left and move_right are empty.")
			if move_up != &"" or move_down != &"":
				warnings.append("Motion mode is Grounded, so move_up and move_down are ignored.")
		if move_speed_on and move_faster == &"" and move_slower == &"":
			warnings.append("Move speed modifiers are on, but both modifier actions are empty.")
	
	if gravity_on and motion_mode == MOTION_MODE_FLOATING:
		warnings.append("Gravity is on while motion_mode is floating.")
	
	if jump_on:
		if motion_mode == MOTION_MODE_FLOATING:
			warnings.append("Jump is on while motion_mode is floating.")
		if jump_action == &"":
			warnings.append("Jump is on, but jump_action is empty.")
		if jump_strength_mode == JumpStrengthMode.HEIGHT and (!gravity_on or is_zero_approx(gravity_multiplier)):
			warnings.append("Jump height mode requires gravity_on and a positive gravity_multiplier.")
	
	return warnings
#endregion virtual


#region internal
func _approach_velocity(current: Vector2, target: Vector2, is_decelerating: bool, delta: float) -> Vector2:
	if !move_accel_on:
		return target
	var rate: float = move_deceleration if is_decelerating else move_acceleration
	if is_inf(rate):
		return target
	if delta <= 0.0:
		return current
	return current.move_toward(target, rate * delta)

func _rate_to_time(rate: float) -> float:
	if rate <= 0.0:
		return INF if move_speed > 0.0 else 0.0
	return move_speed / rate

func _time_to_rate(time: float) -> float:
	if time <= 0.0:
		return INF
	return move_speed / time

func _sync_jump_velocity_from_height() -> void:
	var gravity_mag: float = Physics.get_default_gravity_2d().length() * gravity_multiplier
	jump_velocity = sqrt(2.0 * gravity_mag * jump_height) if gravity_mag > 0.0 else 0.0

func _sync_jump_height_from_velocity() -> void:
	var gravity_mag: float = Physics.get_default_gravity_2d().length() * gravity_multiplier
	jump_height = (jump_velocity * jump_velocity) / (2.0 * gravity_mag) if gravity_mag > 0.0 else 0.0

func _get_effective_gravity() -> Vector2:
	if !Engine.is_editor_hint() and is_inside_tree() and _physics_stepped:
		return get_gravity() * gravity_multiplier
	return Physics.get_default_gravity_2d() * gravity_multiplier
#endregion internal
