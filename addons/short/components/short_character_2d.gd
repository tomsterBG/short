# IDEAS:
# - coyote time
# - jump buffer

## A 2D character that can be controlled by input actions.
##
## Supports both top-down ([constant CharacterBody2D.MOTION_MODE_FLOATING]) and platformer ([constant CharacterBody2D.MOTION_MODE_GROUNDED]) movement, optional acceleration, speed modifiers, gravity, and jumping.
##[br]Each feature is toggleable in the inspector and in code.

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

## Movement speed in [code]pixels/second[/code].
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

## Acceleration in [code]pixels/second^2[/code] when moving.
@export_custom(PROPERTY_HINT_NONE, "suffix:px/s²") var move_acceleration: float = 1800.0: set = set_move_acceleration

## Deceleration in [code]pixels/second^2[/code] when no move input is held.
@export_custom(PROPERTY_HINT_NONE, "suffix:px/s²") var move_deceleration: float = 1800.0: set = set_move_deceleration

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

## Multiplier applied to [method PhysicsBody2D.get_gravity].
@export_custom(PROPERTY_HINT_NONE, "suffix:x") var gravity_multiplier: float = 1.0: set = set_gravity_multiplier

@export_group("Jump", "jump_")

## Enables jumping via [member jump_action].
@export_custom(PROPERTY_HINT_GROUP_ENABLE, "") var jump_on: bool = false: set = set_jump_on

## Input action for jumping.
@export_custom(PROPERTY_HINT_INPUT_NAME, "") var jump_action: StringName = &"": set = set_jump_action

## Determines whether [member jump_height] or [member jump_velocity] defines jump strength.
@export var jump_strength_mode: JumpStrengthMode = JumpStrengthMode.HEIGHT: set = set_jump_strength_mode

## Desired jump peak height in [code]pixels[/code] when [member jump_strength_mode] is [constant JumpStrengthMode.HEIGHT].
@export_custom(PROPERTY_HINT_NONE, "suffix:px") var jump_height: float = 120.0: set = set_jump_height

## Direct launch speed in [code]pixels/second[/code] when [member jump_strength_mode] is [constant JumpStrengthMode.VELOCITY].
@export_custom(PROPERTY_HINT_NONE, "suffix:px/s") var jump_velocity: float = 400.0: set = set_jump_velocity

var _jump_queued: bool = false
#endregion variables


#region setters
func set_move_on(value: bool) -> void:
	move_on = value
	if Engine.is_editor_hint(): update_configuration_warnings()

func set_move_speed(value: float) -> void:
	move_speed = maxf(value, 0.0)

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

func set_move_deceleration(value: float) -> void:
	move_deceleration = maxf(value, 0.0)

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
	gravity_multiplier = value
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

func set_jump_velocity(value: float) -> void:
	jump_velocity = maxf(value, 0.0)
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
	var gravity_mag: float = get_gravity().length() * maxf(gravity_multiplier, 0.0)
	if gravity_mag <= 0.0:
		return 0.0
	return sqrt(2.0 * gravity_mag * jump_height)
#endregion getters


#region methods
## Returns [code]true[/code] if the character is currently allowed to jump. Override to customize jump conditions (such as double jumps or coyote time).
func can_jump() -> bool:
	return is_on_floor()

## Attempts to jump if [method can_jump] returns [code]true[/code]. Returns [code]true[/code] if the jump executed.
func jump() -> bool:
	if !can_jump():
		return false
	_jump_logic()
	jumped.emit()
	return true

## Calculates the updated velocity after [param delta] seconds without mutating [member CharacterBody2D.velocity].
func calculate_velocity(current_velocity: Vector2, delta: float, move_direction: Vector2 = get_move_direction(), speed_multi: float = get_move_speed_multi()) -> Vector2:
	var result: Vector2 = current_velocity
	
	if gravity_on:
		result += get_gravity() * gravity_multiplier * delta
	
	if move_on:
		var target_speed: float = move_speed * speed_multi
		if motion_mode == MOTION_MODE_FLOATING:
			var target_vel: Vector2 = move_direction * target_speed
			if move_accel_on:
				var rate: float = move_deceleration if move_direction.is_zero_approx() else move_acceleration
				result = result.move_toward(target_vel, rate * delta)
			else:
				result = target_vel
		else:
			var up: Vector2 = _get_safe_up_direction()
			var vertical_vel: Vector2 = result.project(up)
			var horizontal_vel: Vector2 = result - vertical_vel
			var right: Vector2 = Vector2(-up.y, up.x)
			var target_horizontal: Vector2 = right * move_direction.x * target_speed
			if move_accel_on:
				var rate: float = move_deceleration if is_zero_approx(move_direction.x) else move_acceleration
				horizontal_vel = horizontal_vel.move_toward(target_horizontal, rate * delta)
			else:
				horizontal_vel = target_horizontal
			result = horizontal_vel + vertical_vel
	
	return result

## Runs one simulation step: updates [member CharacterBody2D.velocity], handles queued jumps, and calls [method CharacterBody2D.move_and_slide].
func simulate_movement(delta: float, move_direction: Vector2 = get_move_direction(), speed_multi: float = get_move_speed_multi()) -> void:
	velocity = calculate_velocity(velocity, delta, move_direction, speed_multi)
	if jump_on and _jump_queued:
		_jump_queued = false
		jump()
	move_and_slide()
#endregion methods


#region virtual
## Virtual method executed when [method jump] succeeds. Override to replace or extend jump behavior.
func _jump_logic() -> void:
	var up: Vector2 = _get_safe_up_direction()
	velocity = velocity.slide(up) + up * get_jump_speed()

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

func _process(delta: float) -> void:
	if Engine.is_editor_hint() or simulation_mode != SimulationMode.PROCESS: return
	simulate_movement(delta)

func _physics_process(delta: float) -> void:
	if Engine.is_editor_hint() or simulation_mode != SimulationMode.PHYSICS_PROCESS: return
	simulate_movement(delta)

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
		if jump_action == &"":
			warnings.append("Jump is on, but jump_action is empty.")
		if jump_strength_mode == JumpStrengthMode.HEIGHT and (!gravity_on or gravity_multiplier <= 0.0):
			warnings.append("Jump height mode requires gravity_on and a positive gravity_multiplier.")
	
	return warnings
#endregion virtual


#region internal
func _get_safe_up_direction() -> Vector2:
	return up_direction.normalized() if !up_direction.is_zero_approx() else Vector2.UP
#endregion internal
