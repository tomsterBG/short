extends GutTest


#region variables
var character: ShortCharacter2D
#endregion variables


#region getters
func _get_property_usage(obj: Object, prop_name: StringName) -> int:
	for prop: Dictionary in obj.get_property_list():
		if prop.name == prop_name:
			return prop.usage
	return 0
#endregion getters


#region methods
func _add_rect_shape(body: CollisionObject2D, size := Vector2(20.0, 20.0)) -> void:
	var shape := CollisionShape2D.new()
	var rect := RectangleShape2D.new()
	rect.size = size
	shape.shape = rect
	body.add_child(shape)

func _add_floor(pos := Vector2(0.0, 20.0), size := Vector2(200.0, 20.0)) -> StaticBody2D:
	var floor_body := StaticBody2D.new()
	floor_body.position = pos
	_add_rect_shape(floor_body, size)
	add_child_autofree(floor_body)
	return floor_body
#endregion methods


#region virtual
func before_each() -> void:
	character = ShortCharacter2D.new()
	add_child_autofree(character)
	watch_signals(character)

func after_each() -> void:
	Input.action_release(&"walk_left")
	Input.action_release(&"walk_right")
	Input.action_release(&"walk_up")
	Input.action_release(&"walk_down")
#endregion virtual


#region tests
func test_initial_values() -> void:
	assert_eq(character.simulation_mode, ShortCharacter2D.SimulationMode.PHYSICS_PROCESS)
	assert_true(character.input_on)
	
	assert_eq(character.move_on, false)
	assert_eq(character.move_speed, 300.0)
	assert_eq(character.move_left, &"")
	assert_eq(character.move_right, &"")
	assert_eq(character.move_up, &"")
	assert_eq(character.move_down, &"")
	
	assert_eq(character.move_accel_on, false)
	assert_eq(character.move_accel_mode, ShortCharacter2D.MoveAccelMode.ACCELERATION)
	assert_eq(character.move_acceleration, 1500.0)
	assert_eq(character.move_deceleration, 1500.0)
	assert_eq(character.move_accel_time, 0.2)
	assert_eq(character.move_decel_time, 0.2)
	
	assert_eq(character.move_speed_on, false)
	assert_eq(character.move_faster, &"")
	assert_eq(character.move_slower, &"")
	assert_eq(character.move_speed_fast, 1.5)
	assert_eq(character.move_speed_slow, 0.5)
	
	assert_eq(character.gravity_on, false)
	assert_eq(character.gravity_multiplier, 1.0)
	
	assert_eq(character.jump_on, false)
	assert_eq(character.jump_action, &"")
	assert_eq(character.jump_strength_mode, ShortCharacter2D.JumpStrengthMode.HEIGHT)
	assert_almost_eq(character.jump_height, 90.0, GConst.ERROR_INTERVAL)
	assert_eq(character.jump_velocity, 420.0)
	assert_eq(character.jump_max_air_jumps, 0)
	assert_eq(character.jump_air_jumps_left, 0)
	assert_eq(character.jump_coyote_time, 0.0)
	assert_eq(character.jump_coyote_time_left, 0.0)
	assert_eq(character.jump_buffer_time, 0.0)
	assert_eq(character.jump_buffer_time_left, 0.0)

func test_initial_method_values() -> void:
	assert_eq(character.get_move_direction(), Vector2.ZERO)
	assert_eq(character.get_move_speed_multi(), 1.0)
	assert_almost_eq(character.get_jump_speed(), 420.0, GConst.ERROR_INTERVAL)
	assert_false(character.can_jump())
	assert_eq(character.calculate_velocity(Vector2.ZERO, 0.1), Vector2.ZERO)
	assert_eq(character._get_configuration_warnings(), PackedStringArray([]))

func test_move_and_accel_setters() -> void:
	# Clamping.
	character.move_speed = -50.0
	assert_eq(character.move_speed, 0.0)
	character.move_acceleration = -10.0
	assert_eq(character.move_acceleration, 0.0)
	assert_eq(character.move_accel_time, 0.0)
	character.move_deceleration = -10.0
	assert_eq(character.move_deceleration, 0.0)
	assert_eq(character.move_decel_time, 0.0)
	character.move_accel_time = -1.0
	assert_eq(character.move_accel_time, 0.0)
	assert_eq(character.move_acceleration, INF)
	character.move_decel_time = -1.0
	assert_eq(character.move_decel_time, 0.0)
	assert_eq(character.move_deceleration, INF)
	
	# Rate <-> Time syncing.
	character.move_speed = 300.0
	character.move_acceleration = 600.0
	assert_almost_eq(character.move_accel_time, 0.5, GConst.ERROR_INTERVAL)
	character.move_accel_time = 0.25
	assert_almost_eq(character.move_acceleration, 1200.0, GConst.ERROR_INTERVAL)
	
	character.move_deceleration = 150.0
	assert_almost_eq(character.move_decel_time, 2.0, GConst.ERROR_INTERVAL)
	character.move_decel_time = 0.5
	assert_almost_eq(character.move_deceleration, 600.0, GConst.ERROR_INTERVAL)
	
	# Zero edge cases -> INF.
	character.move_acceleration = 0.0
	assert_eq(character.move_accel_time, INF)
	character.move_accel_time = 0.0
	assert_eq(character.move_acceleration, INF)
	character.move_deceleration = 0.0
	assert_eq(character.move_decel_time, INF)
	character.move_decel_time = 0.0
	assert_eq(character.move_deceleration, INF)
	
	# move_speed changes preserve active MoveAccelMode.
	character.move_accel_mode = ShortCharacter2D.MoveAccelMode.ACCELERATION
	character.move_acceleration = 1000.0
	character.move_deceleration = 500.0
	character.move_speed = 500.0
	assert_almost_eq(character.move_accel_time, 0.5, GConst.ERROR_INTERVAL)
	assert_almost_eq(character.move_decel_time, 1.0, GConst.ERROR_INTERVAL)
	
	character.move_accel_mode = ShortCharacter2D.MoveAccelMode.TIME
	character.move_accel_time = 0.2
	character.move_decel_time = 0.4
	character.move_speed = 400.0
	assert_almost_eq(character.move_acceleration, 2000.0, GConst.ERROR_INTERVAL)
	assert_almost_eq(character.move_deceleration, 1000.0, GConst.ERROR_INTERVAL)

func test_gravity_and_jump_setters() -> void:
	# Clamping.
	character.gravity_multiplier = -2.0
	assert_eq(character.gravity_multiplier, 0.0)
	assert_eq(character.jump_velocity, 0.0)
	
	character.gravity_multiplier = 1.0
	character.jump_height = -10.0
	assert_eq(character.jump_height, 0.0)
	assert_eq(character.jump_velocity, 0.0)
	character.jump_velocity = -10.0
	assert_eq(character.jump_velocity, 0.0)
	assert_eq(character.jump_height, 0.0)
	
	# Height <-> Velocity syncing (assumes default 980 px/s^2 project gravity).
	character.jump_height = 160.0
	assert_almost_eq(character.jump_velocity, 560.0, GConst.ERROR_INTERVAL)
	character.jump_velocity = 420.0
	assert_almost_eq(character.jump_height, 90.0, GConst.ERROR_INTERVAL)
	
	# gravity_multiplier preserves active JumpStrengthMode.
	character.jump_strength_mode = ShortCharacter2D.JumpStrengthMode.HEIGHT
	character.jump_height = 90.0
	character.gravity_multiplier = 4.0
	assert_almost_eq(character.jump_height, 90.0, GConst.ERROR_INTERVAL)
	assert_almost_eq(character.jump_velocity, 840.0, GConst.ERROR_INTERVAL)
	
	character.jump_strength_mode = ShortCharacter2D.JumpStrengthMode.VELOCITY
	character.gravity_multiplier = 1.0
	character.jump_velocity = 560.0
	character.gravity_multiplier = 4.0
	assert_almost_eq(character.jump_velocity, 560.0, GConst.ERROR_INTERVAL)
	assert_almost_eq(character.jump_height, 40.0, GConst.ERROR_INTERVAL)
	
	# Air jump & timer clamping.
	character.jump_max_air_jumps = -3
	assert_eq(character.jump_max_air_jumps, 0)
	character.jump_max_air_jumps = 2
	assert_eq(character.jump_air_jumps_left, 2)
	character.jump_air_jumps_left = 5
	assert_eq(character.jump_air_jumps_left, 2)
	character.jump_air_jumps_left = -1
	assert_eq(character.jump_air_jumps_left, 0)
	character.jump_air_jumps_left = 2
	character.jump_max_air_jumps = 1
	assert_eq(character.jump_air_jumps_left, 1)
	
	character.jump_coyote_time = -1.0
	assert_eq(character.jump_coyote_time, 0.0)
	character.jump_buffer_time = -1.0
	assert_eq(character.jump_buffer_time, 0.0)

func test_one_source_of_truth_property_usage() -> void:
	for stored_prop: StringName in [&"move_acceleration", &"move_deceleration", &"jump_velocity"]:
		var usage: int = _get_property_usage(character, stored_prop)
		assert_ne(usage & PROPERTY_USAGE_EDITOR, 0, "%s must be editable in editor." % stored_prop)
		assert_ne(usage & PROPERTY_USAGE_STORAGE, 0, "%s must be stored." % stored_prop)
	
	for derived_prop: StringName in [&"move_accel_time", &"move_decel_time", &"jump_height"]:
		var usage: int = _get_property_usage(character, derived_prop)
		assert_ne(usage & PROPERTY_USAGE_EDITOR, 0, "%s must be editable in editor." % derived_prop)
		assert_eq(usage & PROPERTY_USAGE_STORAGE, 0, "%s must NOT be stored." % derived_prop)

func test_derived_property_revert_defaults() -> void:
	for derived_prop: StringName in [&"move_accel_time", &"move_decel_time", &"jump_height"]:
		assert_true(character.property_can_revert(derived_prop))
	
	assert_almost_eq(character.property_get_revert(&"move_accel_time"), 0.2, GConst.ERROR_INTERVAL)
	assert_almost_eq(character.property_get_revert(&"move_decel_time"), 0.2, GConst.ERROR_INTERVAL)
	assert_almost_eq(character.property_get_revert(&"jump_height"), 90.0, GConst.ERROR_INTERVAL)
	
	# Mode-aware revert keeps non-active fields aligned with stored defaults.
	character.move_accel_mode = ShortCharacter2D.MoveAccelMode.ACCELERATION
	character.move_speed = 600.0
	assert_almost_eq(character.property_get_revert(&"move_accel_time"), 0.4, GConst.ERROR_INTERVAL)
	character.move_accel_mode = ShortCharacter2D.MoveAccelMode.TIME
	assert_almost_eq(character.property_get_revert(&"move_accel_time"), 0.2, GConst.ERROR_INTERVAL)
	
	character.jump_strength_mode = ShortCharacter2D.JumpStrengthMode.VELOCITY
	character.gravity_multiplier = 2.0
	assert_almost_eq(character.property_get_revert(&"jump_height"), 45.0, GConst.ERROR_INTERVAL)
	character.jump_strength_mode = ShortCharacter2D.JumpStrengthMode.HEIGHT
	assert_almost_eq(character.property_get_revert(&"jump_height"), 90.0, GConst.ERROR_INTERVAL)

func test_scene_serialization_preserves_modes() -> void:
	character.move_accel_mode = ShortCharacter2D.MoveAccelMode.TIME
	character.move_speed = 600.0
	character.move_accel_time = 0.2
	
	character.jump_strength_mode = ShortCharacter2D.JumpStrengthMode.VELOCITY
	character.gravity_multiplier = 2.0
	character.jump_velocity = 420.0
	
	var packed := PackedScene.new()
	assert_eq(packed.pack(character), OK)
	var copy := packed.instantiate() as ShortCharacter2D
	add_child_autofree(copy)
	
	assert_eq(copy.move_accel_mode, ShortCharacter2D.MoveAccelMode.TIME)
	assert_eq(copy.move_speed, 600.0)
	assert_almost_eq(copy.move_accel_time, 0.2, GConst.ERROR_INTERVAL)
	assert_almost_eq(copy.move_acceleration, 3000.0, GConst.ERROR_INTERVAL)
	
	assert_eq(copy.jump_strength_mode, ShortCharacter2D.JumpStrengthMode.VELOCITY)
	assert_eq(copy.gravity_multiplier, 2.0)
	assert_almost_eq(copy.jump_velocity, 420.0, GConst.ERROR_INTERVAL)

func test_get_move_direction() -> void:
	character.motion_mode = CharacterBody2D.MOTION_MODE_FLOATING
	character.move_left = &"walk_left"
	character.move_right = &"walk_right"
	character.move_up = &"walk_up"
	character.move_down = &"walk_down"
	
	Input.action_press(&"walk_left")
	assert_eq(character.get_move_direction(), Vector2.LEFT)
	Input.action_press(&"walk_up")
	assert_eq(character.get_move_direction(), (Vector2.LEFT + Vector2.UP).normalized())
	Input.action_press(&"walk_right")
	assert_eq(character.get_move_direction(), Vector2.UP)
	Input.action_press(&"walk_down")
	assert_eq(character.get_move_direction(), Vector2.ZERO, "Opposite vertical inputs cancel.")
	
	Input.action_release(&"walk_left")
	Input.action_release(&"walk_right")
	Input.action_release(&"walk_up")
	Input.action_release(&"walk_down")
	
	Input.action_press(&"walk_down", 0.5)
	assert_almost_eq(character.get_move_direction().y, 0.5, GConst.ERROR_INTERVAL)
	Input.action_release(&"walk_down")
	
	# Grounded mode ignores vertical actions and supports horizontal canceling/analog.
	character.motion_mode = CharacterBody2D.MOTION_MODE_GROUNDED
	Input.action_press(&"walk_up")
	Input.action_press(&"walk_down")
	assert_eq(character.get_move_direction(), Vector2.ZERO)
	Input.action_press(&"walk_right", 0.4)
	assert_almost_eq(character.get_move_direction().x, 0.4, GConst.ERROR_INTERVAL)
	Input.action_press(&"walk_left", 0.4)
	assert_almost_eq(character.get_move_direction().x, 0.0, GConst.ERROR_INTERVAL)
	
	Input.action_release(&"walk_left")
	Input.action_release(&"walk_right")
	Input.action_release(&"walk_up")
	Input.action_release(&"walk_down")
	
	# Grounded mode maps input along right = Vector2(-up_direction.y, up_direction.x).
	character.up_direction = Vector2.RIGHT
	Input.action_press(&"walk_right")
	assert_eq(character.get_move_direction(), Vector2.DOWN)
	Input.action_release(&"walk_right")
	character.up_direction = Vector2.UP
	
	# Upside-down up_direction maps right input to Vector2.LEFT.
	character.up_direction = Vector2.DOWN
	Input.action_press(&"walk_right")
	assert_eq(character.get_move_direction(), Vector2.LEFT)
	Input.action_release(&"walk_right")
	character.up_direction = Vector2.UP
	
	# Non-existent actions and input_on = false return ZERO without InputMap errors.
	character.move_left = &"missing_left"
	character.move_right = &"missing_right"
	assert_eq(character.get_move_direction(), Vector2.ZERO)
	character.move_left = &"walk_left"
	character.move_right = &"walk_right"
	
	Input.action_press(&"walk_right")
	character.input_on = false
	assert_eq(character.get_move_direction(), Vector2.ZERO)
	character.input_on = true
	Input.action_release(&"walk_right")

func test_get_move_speed_multi() -> void:
	character.move_faster = &"walk_up"
	character.move_slower = &"walk_down"
	
	Input.action_press(&"walk_up")
	assert_eq(character.get_move_speed_multi(), 1.0, "Ignored when move_speed_on is false.")
	
	character.move_speed_on = true
	assert_eq(character.get_move_speed_multi(), 1.5)
	Input.action_press(&"walk_down")
	assert_almost_eq(character.get_move_speed_multi(), 0.75, GConst.ERROR_INTERVAL)
	Input.action_release(&"walk_up")
	assert_eq(character.get_move_speed_multi(), 0.5)
	Input.action_release(&"walk_down")
	assert_eq(character.get_move_speed_multi(), 1.0)
	
	character.input_on = false
	Input.action_press(&"walk_up")
	assert_eq(character.get_move_speed_multi(), 1.0)
	character.input_on = true
	Input.action_release(&"walk_up")
	
	character.move_faster = &"missing_fast"
	character.move_slower = &"missing_slow"
	assert_eq(character.get_move_speed_multi(), 1.0)

func test_get_jump_speed() -> void:
	character.jump_strength_mode = ShortCharacter2D.JumpStrengthMode.HEIGHT
	character.jump_height = 160.0
	assert_almost_eq(character.get_jump_speed(), 560.0, GConst.ERROR_INTERVAL)
	
	character.gravity_multiplier = 0.0
	assert_eq(character.get_jump_speed(), 0.0)
	
	character.jump_strength_mode = ShortCharacter2D.JumpStrengthMode.VELOCITY
	character.jump_velocity = 350.0
	assert_eq(character.get_jump_speed(), 350.0)

func test_get_jump_speed_with_area_gravity() -> void:
	character.simulation_mode = ShortCharacter2D.SimulationMode.MANUAL
	character.gravity_multiplier = 1.0
	_add_rect_shape(character)
	
	var area := Area2D.new()
	area.gravity_space_override = Area2D.SPACE_OVERRIDE_REPLACE
	area.gravity_point = false
	area.gravity_direction = Vector2.DOWN
	area.gravity = 490.0
	_add_rect_shape(area, Vector2(200.0, 200.0))
	add_child_autofree(area)
	
	# Area2D gravity overrides on a kinematic body require physics steps + motion/overlap flush.
	await wait_physics_frames(2)
	character.move_and_slide()
	await wait_physics_frames(2)
	assert_almost_eq(character.get_gravity().y, 490.0, GConst.ERROR_INTERVAL)
	
	character.jump_strength_mode = ShortCharacter2D.JumpStrengthMode.HEIGHT
	character.jump_height = 90.0
	assert_almost_eq(character.get_jump_speed(), sqrt(2.0 * 490.0 * 90.0), GConst.ERROR_INTERVAL * 100.0)
	
	character.jump_strength_mode = ShortCharacter2D.JumpStrengthMode.VELOCITY
	character.jump_velocity = 420.0
	assert_almost_eq(character.get_jump_speed(), 420.0, GConst.ERROR_INTERVAL)

func test_can_jump_and_jump() -> void:
	assert_false(character.can_jump())
	assert_false(character.jump())
	assert_signal_not_emitted(character, &"jumped")
	
	# Manual jump() still works when jump_on is false.
	character.jump_on = false
	character.jump_max_air_jumps = 2
	character.jump_strength_mode = ShortCharacter2D.JumpStrengthMode.VELOCITY
	character.jump_velocity = 400.0
	character.velocity = Vector2(150.0, 200.0)
	
	assert_true(character.can_jump())
	assert_true(character.jump())
	assert_signal_emitted(character, &"jumped")
	assert_eq(character.jump_air_jumps_left, 1)
	assert_eq(character.velocity, Vector2(150.0, -400.0))
	
	assert_true(character.jump())
	assert_eq(character.jump_air_jumps_left, 0)
	assert_false(character.can_jump())
	assert_false(character.jump())
	
	# Custom up_direction + non-perpendicular velocity strips vertical component along up_direction.
	character.jump_air_jumps_left = 1
	character.up_direction = Vector2.RIGHT
	character.velocity = Vector2(-50.0, 120.0)
	assert_true(character.jump())
	assert_eq(character.velocity, Vector2(400.0, 120.0))
	
	character.jump_air_jumps_left = 1
	var diag_up: Vector2 = Vector2.UP.rotated(deg_to_rad(45.0))
	character.up_direction = diag_up
	character.velocity = Vector2(100.0, 0.0)
	assert_true(character.jump())
	var expected_vel: Vector2 = Vector2(100.0, 0.0).slide(diag_up) + diag_up * 400.0
	assert_almost_eq(character.velocity.x, expected_vel.x, GConst.ERROR_INTERVAL * 100.0)
	assert_almost_eq(character.velocity.y, expected_vel.y, GConst.ERROR_INTERVAL * 100.0)

func test_jump_virtual_overrides() -> void:
	var custom := CustomJumpCharacter.new()
	add_child_autofree(custom)
	watch_signals(custom)
	
	custom.allow_jump = false
	assert_false(custom.jump())
	assert_false(custom.did_custom_logic)
	assert_signal_not_emitted(custom, &"jumped")
	
	custom.allow_jump = true
	assert_true(custom.jump())
	assert_true(custom.did_custom_logic)
	assert_signal_emitted(custom, &"jumped")

func test_calculate_velocity_floating() -> void:
	character.motion_mode = CharacterBody2D.MOTION_MODE_FLOATING
	
	# Base case: everything disabled.
	assert_eq(character.calculate_velocity(Vector2(25.0, -10.0), 0.1, Vector2.RIGHT, 2.0), Vector2(25.0, -10.0))
	
	# Gravity.
	character.gravity_on = true
	character.gravity_multiplier = 2.0
	assert_eq(character.calculate_velocity(Vector2.ZERO, 0.1, Vector2.ZERO, 1.0), Physics.get_default_gravity_2d() * 2.0 * 0.1)
	assert_eq(character.calculate_velocity(Vector2.ZERO, 0.0, Vector2.ZERO, 1.0), Vector2.ZERO)
	character.gravity_on = false
	
	# Instant move & live input defaults.
	character.move_on = true
	assert_eq(character.calculate_velocity(Vector2.ZERO, 0.1, Vector2.RIGHT, 2.0), Vector2(600.0, 0.0))
	character.move_left = &"walk_left"
	Input.action_press(&"walk_left")
	assert_eq(character.calculate_velocity(Vector2.ZERO, 0.1), Vector2(-300.0, 0.0))
	Input.action_release(&"walk_left")
	
	# Acceleration, steering reversal, deceleration, and delta == 0.0.
	character.move_accel_on = true
	character.move_acceleration = 1500.0
	character.move_deceleration = 500.0
	assert_eq(character.calculate_velocity(Vector2.ZERO, 0.1, Vector2.RIGHT, 1.0), Vector2(150.0, 0.0))
	assert_eq(character.calculate_velocity(Vector2(150.0, 0.0), 0.1, Vector2.LEFT, 1.0), Vector2.ZERO, "Reversing uses move_acceleration.")
	assert_eq(character.calculate_velocity(Vector2(300.0, 0.0), 0.1, Vector2.ZERO, 1.0), Vector2(250.0, 0.0))
	assert_eq(character.calculate_velocity(Vector2(120.0, 0.0), 0.0, Vector2.RIGHT, 1.0), Vector2(120.0, 0.0))
	
	# Instant snap (INF rate) even at delta == 0.0 must not produce NAN.
	character.move_accel_time = 0.0
	assert_eq(character.calculate_velocity(Vector2.ZERO, 0.0, Vector2.RIGHT, 1.0), Vector2(300.0, 0.0))

func test_calculate_velocity_grounded() -> void:
	character.motion_mode = CharacterBody2D.MOTION_MODE_GROUNDED
	character.gravity_on = true
	character.move_on = true
	
	# Instant horizontal snap preserves vertical gravity (including zeroing horizontal on no input).
	var expected_y: float = Physics.get_default_gravity_2d().y * 0.1
	var result: Vector2 = character.calculate_velocity(Vector2(0.0, 100.0), 0.1, Vector2.RIGHT, 1.0)
	assert_almost_eq(result.x, 300.0, GConst.ERROR_INTERVAL)
	assert_almost_eq(result.y, 100.0 + expected_y, GConst.ERROR_INTERVAL)
	
	result = character.calculate_velocity(Vector2(300.0, 100.0), 0.1, Vector2.ZERO, 1.0)
	assert_almost_eq(result.x, 0.0, GConst.ERROR_INTERVAL)
	assert_almost_eq(result.y, 100.0 + expected_y, GConst.ERROR_INTERVAL)
	
	# Acceleration & deceleration only affect horizontal axis.
	character.move_accel_on = true
	character.move_acceleration = 1500.0
	character.move_deceleration = 500.0
	result = character.calculate_velocity(Vector2(0.0, 100.0), 0.1, Vector2.RIGHT, 1.0)
	assert_almost_eq(result.x, 150.0, GConst.ERROR_INTERVAL)
	assert_almost_eq(result.y, 100.0 + expected_y, GConst.ERROR_INTERVAL)
	
	result = character.calculate_velocity(Vector2(300.0, 100.0), 0.1, Vector2.ZERO, 1.0)
	assert_almost_eq(result.x, 250.0, GConst.ERROR_INTERVAL)
	assert_almost_eq(result.y, 100.0 + expected_y, GConst.ERROR_INTERVAL)
	
	# Custom up_direction (wall-running: up = RIGHT, world-space move_direction = DOWN).
	character.gravity_on = false
	character.move_accel_on = false
	character.up_direction = Vector2.RIGHT
	result = character.calculate_velocity(Vector2(-50.0, 0.0), 0.1, Vector2.DOWN, 1.0)
	assert_almost_eq(result.x, -50.0, GConst.ERROR_INTERVAL)
	assert_almost_eq(result.y, 300.0, GConst.ERROR_INTERVAL)
	
	# Upside-down up_direction.
	character.up_direction = Vector2.DOWN
	result = character.calculate_velocity(Vector2(0.0, 50.0), 0.1, Vector2.LEFT, 1.0)
	assert_almost_eq(result.x, -300.0, GConst.ERROR_INTERVAL)
	assert_almost_eq(result.y, 50.0, GConst.ERROR_INTERVAL)
	character.up_direction = Vector2.UP

func test_simulation_modes() -> void:
	character.motion_mode = CharacterBody2D.MOTION_MODE_FLOATING
	character.move_on = true
	character.move_right = &"walk_right"
	Input.action_press(&"walk_right")
	
	character.simulation_mode = ShortCharacter2D.SimulationMode.PHYSICS_PROCESS
	character._process(0.1)
	assert_eq(character.position, Vector2.ZERO, "PHYSICS_PROCESS ignores _process.")
	character._physics_process(0.1)
	var after_physics_x: float = character.position.x
	assert_gt(after_physics_x, 0.0, "PHYSICS_PROCESS steps in _physics_process.")
	
	character.simulation_mode = ShortCharacter2D.SimulationMode.PROCESS
	character._physics_process(0.1)
	assert_eq(character.position.x, after_physics_x, "PROCESS ignores _physics_process.")
	character._process(0.1)
	var after_process_x: float = character.position.x
	assert_gt(after_process_x, after_physics_x, "PROCESS steps in _process.")
	
	character.simulation_mode = ShortCharacter2D.SimulationMode.MANUAL
	character._physics_process(0.1)
	character._process(0.1)
	assert_eq(character.position.x, after_process_x, "MANUAL ignores both process hooks.")

func test_simulate_movement_and_jump_input() -> void:
	character.simulation_mode = ShortCharacter2D.SimulationMode.PHYSICS_PROCESS
	character.motion_mode = CharacterBody2D.MOTION_MODE_GROUNDED
	character.move_on = true
	character.jump_on = true
	character.jump_action = &"walk_up"
	character.jump_max_air_jumps = 1
	character.jump_strength_mode = ShortCharacter2D.JumpStrengthMode.VELOCITY
	character.jump_velocity = 400.0
	
	var event := InputEventAction.new()
	event.action = &"walk_up"
	event.pressed = true
	character._unhandled_input(event)
	assert_signal_emitted(character, &"jump_pressed")
	
	var delta: float = get_physics_process_delta_time()
	character.simulate_movement(delta, Vector2.RIGHT, 1.0)
	assert_signal_emitted(character, &"jumped")
	assert_eq(character.jump_air_jumps_left, 0)
	assert_almost_eq(character.velocity.x, 300.0, GConst.ERROR_INTERVAL)
	assert_almost_eq(character.velocity.y, -400.0, GConst.ERROR_INTERVAL)
	assert_almost_eq(character.position.x, 300.0 * delta, GConst.ERROR_INTERVAL)
	assert_almost_eq(character.position.y, -400.0 * delta, GConst.ERROR_INTERVAL)
	
	# input_on = false and non-existent jump_action are safely ignored in PHYSICS_PROCESS mode.
	character.input_on = false
	character.jump_air_jumps_left = 1
	character._unhandled_input(event)
	assert_signal_emit_count(character, &"jump_pressed", 1)
	character.input_on = true
	
	character.jump_action = &"missing_jump"
	character._unhandled_input(event)
	assert_signal_emit_count(character, &"jump_pressed", 1)
	character.jump_action = &"walk_up"
	
	# MANUAL mode ignores _unhandled_input.
	character.simulation_mode = ShortCharacter2D.SimulationMode.MANUAL
	character.jump_air_jumps_left = 1
	character._unhandled_input(event)
	assert_signal_emit_count(character, &"jump_pressed", 1)
	character.simulate_movement(delta, Vector2.ZERO, 1.0)
	assert_signal_emit_count(character, &"jumped", 1)

func test_jump_on_toggled_off_clears_queued_jump() -> void:
	character.simulation_mode = ShortCharacter2D.SimulationMode.PHYSICS_PROCESS
	character.motion_mode = CharacterBody2D.MOTION_MODE_GROUNDED
	character.jump_on = true
	character.jump_action = &"walk_up"
	character.jump_max_air_jumps = 1
	
	var event := InputEventAction.new()
	event.action = &"walk_up"
	event.pressed = true
	character._unhandled_input(event)
	
	character.jump_on = false
	character.simulate_movement(0.016, Vector2.ZERO, 1.0)
	character.jump_on = true
	character.simulate_movement(0.016, Vector2.ZERO, 1.0)
	assert_signal_not_emitted(character, &"jumped")

func test_floor_landing_refreshes_air_jumps() -> void:
	character.simulation_mode = ShortCharacter2D.SimulationMode.MANUAL
	character.motion_mode = CharacterBody2D.MOTION_MODE_GROUNDED
	character.gravity_on = true
	character.jump_on = true
	character.jump_max_air_jumps = 2
	character.jump_air_jumps_left = 0
	
	_add_rect_shape(character)
	_add_floor()
	await wait_physics_frames(2)
	
	character.simulate_movement(1.0 / 60.0, Vector2.ZERO, 1.0)
	assert_true(character.is_on_floor())
	assert_eq(character.jump_air_jumps_left, 2)
	
	assert_true(character.jump())
	assert_eq(character.jump_air_jumps_left, 2, "Grounded jump does not consume an air jump.")

func test_coyote_time() -> void:
	character.simulation_mode = ShortCharacter2D.SimulationMode.MANUAL
	character.motion_mode = CharacterBody2D.MOTION_MODE_GROUNDED
	character.gravity_on = true
	character.jump_on = true
	character.jump_coyote_time = 0.15
	character.jump_max_air_jumps = 1
	
	_add_rect_shape(character)
	var floor_body := _add_floor(Vector2(0.0, 20.0), Vector2(20.0, 20.0))
	await wait_physics_frames(2)
	
	character.simulate_movement(1.0 / 60.0, Vector2.ZERO, 1.0)
	assert_true(character.is_on_floor())
	assert_almost_eq(character.jump_coyote_time_left, 0.15, GConst.ERROR_INTERVAL)
	
	# Leave floor and step 0.05s: still within coyote window.
	floor_body.position = Vector2(500.0, 20.0)
	await wait_physics_frames(1)
	character.simulate_movement(0.05, Vector2.ZERO, 1.0)
	assert_false(character.is_on_floor())
	assert_true(character.can_jump())
	assert_true(character.jump())
	assert_eq(character.jump_air_jumps_left, 1, "Coyote jump must not consume an air jump.")
	assert_eq(character.jump_coyote_time_left, 0.0, "Coyote time resets after jumping.")
	
	assert_true(character.jump())
	assert_eq(character.jump_air_jumps_left, 0, "Second jump consumes air jump.")
	assert_false(character.jump())
	
	# Step past coyote window without jumping -> falls back to air jump.
	floor_body.position = Vector2(0.0, 20.0)
	character.position = Vector2.ZERO
	character.velocity = Vector2.ZERO
	await wait_physics_frames(1)
	character.simulate_movement(1.0 / 60.0, Vector2.ZERO, 1.0)
	assert_true(character.is_on_floor())
	floor_body.position = Vector2(500.0, 20.0)
	await wait_physics_frames(1)
	character.simulate_movement(0.2, Vector2.ZERO, 1.0)
	assert_eq(character.jump_coyote_time_left, 0.0)
	assert_true(character.jump())
	assert_eq(character.jump_air_jumps_left, 0)

func test_jump_buffer() -> void:
	character.simulation_mode = ShortCharacter2D.SimulationMode.MANUAL
	character.motion_mode = CharacterBody2D.MOTION_MODE_GROUNDED
	character.gravity_on = true
	character.jump_on = true
	character.jump_action = &"walk_up"
	character.jump_buffer_time = 0.15
	character.jump_strength_mode = ShortCharacter2D.JumpStrengthMode.VELOCITY
	character.jump_velocity = 400.0
	
	_add_rect_shape(character)
	_add_floor(Vector2(0.0, 22.0))
	await wait_physics_frames(2)
	
	var event := InputEventAction.new()
	event.action = &"walk_up"
	event.pressed = true
	character.simulation_mode = ShortCharacter2D.SimulationMode.PHYSICS_PROCESS
	character._unhandled_input(event)
	character.simulation_mode = ShortCharacter2D.SimulationMode.MANUAL
	assert_almost_eq(character.jump_buffer_time_left, 0.15, GConst.ERROR_INTERVAL)
	
	character.velocity = Vector2(0.0, 200.0)
	character.simulate_movement(0.05, Vector2.ZERO, 1.0)
	assert_signal_emitted(character, &"jumped")
	assert_eq(character.jump_buffer_time_left, 0.0)
	
	# Buffer expires before landing -> no jump on landing.
	character.position = Vector2(0.0, -50.0)
	character.velocity = Vector2.ZERO
	character.simulate_movement(1.0 / 60.0, Vector2.ZERO, 1.0)
	assert_false(character.is_on_floor())
	character.simulation_mode = ShortCharacter2D.SimulationMode.PHYSICS_PROCESS
	character._unhandled_input(event)
	character.simulation_mode = ShortCharacter2D.SimulationMode.MANUAL
	character.simulate_movement(0.2, Vector2.ZERO, 1.0)
	assert_eq(character.jump_buffer_time_left, 0.0)
	character.position = Vector2.ZERO
	character.velocity = Vector2(0.0, 200.0)
	character.simulate_movement(0.05, Vector2.ZERO, 1.0)
	assert_signal_emit_count(character, &"jumped", 1)

func test_configuration_warnings() -> void:
	assert_eq(character._get_configuration_warnings(), PackedStringArray([]))
	
	character.move_on = true
	character.motion_mode = CharacterBody2D.MOTION_MODE_FLOATING
	assert_gt(character._get_configuration_warnings().size(), 0)
	
	character.move_left = &"walk_left"
	character.move_up = &"walk_up"
	assert_eq(character._get_configuration_warnings(), PackedStringArray([]))
	
	character.motion_mode = CharacterBody2D.MOTION_MODE_GROUNDED
	assert_gt(character._get_configuration_warnings().size(), 0, "move_up warns in Grounded mode.")
	character.move_up = &""
	character.move_down = &"walk_down"
	assert_gt(character._get_configuration_warnings().size(), 0, "move_down warns in Grounded mode.")
	character.move_down = &""
	assert_eq(character._get_configuration_warnings(), PackedStringArray([]))
	
	character.move_speed_on = true
	assert_gt(character._get_configuration_warnings().size(), 0)
	character.move_speed_on = false
	
	character.gravity_on = true
	character.motion_mode = CharacterBody2D.MOTION_MODE_FLOATING
	assert_gt(character._get_configuration_warnings().size(), 0)
	
	character.motion_mode = CharacterBody2D.MOTION_MODE_GROUNDED
	character.jump_on = true
	assert_gt(character._get_configuration_warnings().size(), 0, "Empty jump_action warns.")
	character.jump_action = &"walk_up"
	assert_eq(character._get_configuration_warnings(), PackedStringArray([]))
	
	character.gravity_multiplier = 0.0
	assert_gt(character._get_configuration_warnings().size(), 0, "Height mode with 0 gravity_multiplier warns.")
	character.jump_strength_mode = ShortCharacter2D.JumpStrengthMode.VELOCITY
	assert_eq(character._get_configuration_warnings(), PackedStringArray([]), "Velocity mode works without gravity.")
#endregion tests


#region classes
class CustomJumpCharacter extends ShortCharacter2D:
	var allow_jump: bool = true
	var did_custom_logic: bool = false
	
	
	func can_jump() -> bool:
		return allow_jump
	
	func _jump_logic() -> void:
		did_custom_logic = true
#endregion classes
