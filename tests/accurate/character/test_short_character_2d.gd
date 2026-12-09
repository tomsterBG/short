extends GutTest


#region variables
var character: ShortCharacter2D
#endregion variables


#region getters
func _get_project_gravity() -> Vector2:
	var gravity_vector: Vector2 = ProjectSettings.get_setting("physics/2d/default_gravity_vector", Vector2.DOWN)
	var gravity_strength: float = ProjectSettings.get_setting("physics/2d/default_gravity", 980.0)
	return gravity_vector * gravity_strength
#endregion getters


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
	assert_eq(character.jump_height, 90.0)
	assert_eq(character.jump_velocity, 420.0)
	assert_eq(character.jump_max_air_jumps, 0)
	assert_eq(character.jump_air_jumps_left, 0)
	assert_eq(character.jump_coyote_time, 0.0)
	assert_eq(character.jump_coyote_time_left, 0.0)
	assert_eq(character.jump_buffer_time, 0.0)
	assert_eq(character.jump_buffer_time_left, 0.0)
	
	# Derived initial getter values.
	assert_eq(character.get_move_direction(), Vector2.ZERO)
	assert_eq(character.get_move_speed_multi(), 1.0)
	assert_almost_eq(character.get_jump_speed(), 420.0, GConst.ERROR_INTERVAL)
	assert_false(character.can_jump())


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
	character.jump_velocity = -10.0
	assert_eq(character.jump_velocity, 0.0)
	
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
	
	# Air jump clamping.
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


func test_get_move_direction() -> void:
	# Floating mode: single axes, diagonal normalization, opposite cancel, analog strength.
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
	
	Input.action_release(&"walk_left")
	Input.action_release(&"walk_right")
	Input.action_release(&"walk_up")
	
	Input.action_press(&"walk_down", 0.5)
	assert_almost_eq(character.get_move_direction().y, 0.5, GConst.ERROR_INTERVAL)
	Input.action_release(&"walk_down")
	
	# Grounded mode: vertical actions are ignored.
	character.motion_mode = CharacterBody2D.MOTION_MODE_GROUNDED
	Input.action_press(&"walk_up")
	assert_eq(character.get_move_direction(), Vector2.ZERO)
	Input.action_press(&"walk_right")
	assert_eq(character.get_move_direction(), Vector2.RIGHT)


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


func test_get_jump_speed() -> void:
	character.jump_strength_mode = ShortCharacter2D.JumpStrengthMode.HEIGHT
	character.jump_height = 160.0
	assert_almost_eq(character.get_jump_speed(), 560.0, GConst.ERROR_INTERVAL)
	
	character.gravity_multiplier = 0.0
	assert_eq(character.get_jump_speed(), 0.0)
	
	character.jump_strength_mode = ShortCharacter2D.JumpStrengthMode.VELOCITY
	character.jump_velocity = 350.0
	assert_eq(character.get_jump_speed(), 350.0)


func test_can_jump_and_jump() -> void:
	# Cannot jump when off floor and no air jumps.
	assert_false(character.can_jump())
	assert_false(character.jump())
	assert_signal_not_emitted(character, &"jumped")
	
	# Air jumping consumes air jumps and preserves perpendicular velocity.
	character.jump_max_air_jumps = 2
	character.jump_strength_mode = ShortCharacter2D.JumpStrengthMode.VELOCITY
	character.jump_velocity = 400.0
	character.velocity = Vector2(150.0, 200.0)
	
	assert_true(character.can_jump())
	assert_true(character.jump())
	assert_signal_emitted(character, &"jumped")
	assert_eq(character.jump_air_jumps_left, 1)
	assert_eq(character.velocity, Vector2(150.0, -400.0))
	
	# Second air jump works; third fails.
	assert_true(character.jump())
	assert_eq(character.jump_air_jumps_left, 0)
	assert_false(character.can_jump())
	assert_false(character.jump())
	
	# Custom up_direction + diagonal up_direction.
	character.jump_air_jumps_left = 1
	character.up_direction = Vector2.RIGHT
	character.velocity = Vector2(-50.0, 120.0)
	assert_true(character.jump())
	assert_eq(character.velocity, Vector2(400.0, 120.0))
	
	character.jump_air_jumps_left = 1
	character.up_direction = Vector2.UP.rotated(deg_to_rad(45.0))
	character.velocity = Vector2(50.0, 50.0)
	assert_true(character.jump())
	var expected_velocity: Vector2 = Vector2(50.0, 50.0) + Vector2.UP.rotated(deg_to_rad(45.0)) * 400.0
	assert_almost_eq(character.velocity.x, expected_velocity.x, GConst.ERROR_INTERVAL * 100.0)
	assert_almost_eq(character.velocity.y, expected_velocity.y, GConst.ERROR_INTERVAL * 100.0)


func test_calculate_velocity_floating() -> void:
	character.motion_mode = CharacterBody2D.MOTION_MODE_FLOATING
	
	# Base case: everything disabled.
	assert_eq(character.calculate_velocity(Vector2(25.0, -10.0), 0.1, Vector2.RIGHT, 2.0), Vector2(25.0, -10.0))
	
	# Gravity.
	character.gravity_on = true
	character.gravity_multiplier = 2.0
	assert_eq(character.calculate_velocity(Vector2.ZERO, 0.1, Vector2.ZERO, 1.0), _get_project_gravity() * 2.0 * 0.1)
	character.gravity_on = false
	
	# Instant move with custom direction & speed_multi.
	character.move_on = true
	assert_eq(character.calculate_velocity(Vector2.ZERO, 0.1, Vector2.RIGHT, 2.0), Vector2(600.0, 0.0))
	
	# Live input default parameters.
	character.move_left = &"walk_left"
	Input.action_press(&"walk_left")
	assert_eq(character.calculate_velocity(Vector2.ZERO, 0.1), Vector2(-300.0, 0.0))
	Input.action_release(&"walk_left")
	
	# Acceleration & deceleration.
	character.move_accel_on = true
	character.move_acceleration = 1500.0
	character.move_deceleration = 500.0
	assert_eq(character.calculate_velocity(Vector2.ZERO, 0.1, Vector2.RIGHT, 1.0), Vector2(150.0, 0.0))
	assert_eq(character.calculate_velocity(Vector2(300.0, 0.0), 0.1, Vector2.ZERO, 1.0), Vector2(250.0, 0.0))
	
	# Instant snap (INF rate) even at delta == 0.0 must not produce NAN.
	character.move_accel_time = 0.0
	assert_eq(character.calculate_velocity(Vector2.ZERO, 0.0, Vector2.RIGHT, 1.0), Vector2(300.0, 0.0))


func test_calculate_velocity_grounded() -> void:
	character.motion_mode = CharacterBody2D.MOTION_MODE_GROUNDED
	character.gravity_on = true
	character.move_on = true
	
	# Preserves vertical gravity while replacing horizontal velocity.
	var expected_y: float = _get_project_gravity().y * 0.1
	var result: Vector2 = character.calculate_velocity(Vector2(0.0, 100.0), 0.1, Vector2.RIGHT, 1.0)
	assert_almost_eq(result.x, 300.0, GConst.ERROR_INTERVAL)
	assert_almost_eq(result.y, 100.0 + expected_y, GConst.ERROR_INTERVAL)
	
	# Acceleration only affects horizontal axis.
	character.move_accel_on = true
	character.move_acceleration = 1500.0
	result = character.calculate_velocity(Vector2(0.0, 100.0), 0.1, Vector2.RIGHT, 1.0)
	assert_almost_eq(result.x, 150.0, GConst.ERROR_INTERVAL)
	assert_almost_eq(result.y, 100.0 + expected_y, GConst.ERROR_INTERVAL)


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
	
	# MANUAL mode ignores _unhandled_input.
	character.simulation_mode = ShortCharacter2D.SimulationMode.MANUAL
	character.jump_air_jumps_left = 1
	character._unhandled_input(event)
	assert_signal_emit_count(character, &"jump_pressed", 1)
	character.simulate_movement(delta, Vector2.ZERO, 1.0)
	assert_signal_emit_count(character, &"jumped", 1)


func test_floor_landing_refreshes_air_jumps() -> void:
	character.simulation_mode = ShortCharacter2D.SimulationMode.MANUAL
	character.motion_mode = CharacterBody2D.MOTION_MODE_GROUNDED
	character.gravity_on = true
	character.jump_on = true
	character.jump_max_air_jumps = 2
	character.jump_air_jumps_left = 0
	
	var char_shape := CollisionShape2D.new()
	var char_rect := RectangleShape2D.new()
	char_rect.size = Vector2(20.0, 20.0)
	char_shape.shape = char_rect
	character.add_child(char_shape)
	
	var floor_body := StaticBody2D.new()
	floor_body.position = Vector2(0.0, 20.0)
	var floor_shape := CollisionShape2D.new()
	var floor_rect := RectangleShape2D.new()
	floor_rect.size = Vector2(200.0, 20.0)
	floor_shape.shape = floor_rect
	floor_body.add_child(floor_shape)
	add_child_autofree(floor_body)
	
	await wait_physics_frames(2)
	
	character.simulate_movement(1.0 / 60.0, Vector2.ZERO, 1.0)
	assert_true(character.is_on_floor())
	assert_eq(character.jump_air_jumps_left, 2)
	
	# Grounded jump does not consume an air jump.
	assert_true(character.jump())
	assert_eq(character.jump_air_jumps_left, 2)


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

func test_coyote_time() -> void:
	character.simulation_mode = ShortCharacter2D.SimulationMode.MANUAL
	character.motion_mode = CharacterBody2D.MOTION_MODE_GROUNDED
	character.gravity_on = true
	character.jump_on = true
	character.jump_coyote_time = 0.15
	character.jump_max_air_jumps = 1
	
	var char_shape := CollisionShape2D.new()
	var char_rect := RectangleShape2D.new()
	char_rect.size = Vector2(20.0, 20.0)
	char_shape.shape = char_rect
	character.add_child(char_shape)
	
	var floor_body := StaticBody2D.new()
	floor_body.position = Vector2(0.0, 20.0)
	var floor_shape := CollisionShape2D.new()
	var floor_rect := RectangleShape2D.new()
	floor_rect.size = Vector2(20.0, 20.0)
	floor_shape.shape = floor_rect
	floor_body.add_child(floor_shape)
	add_child_autofree(floor_body)
	
	await wait_physics_frames(2)
	character.simulate_movement(1.0 / 60.0, Vector2.ZERO, 1.0)
	assert_true(character.is_on_floor())
	assert_almost_eq(character.jump_coyote_time_left, 0.15, GConst.ERROR_INTERVAL)
	
	# Leave floor and step 0.05s: still within coyote window, jump must NOT consume air jump.
	floor_body.position = Vector2(500.0, 20.0)
	await wait_physics_frames(1)
	character.simulate_movement(0.05, Vector2.ZERO, 1.0)
	assert_false(character.is_on_floor())
	assert_true(character.can_jump())
	assert_true(character.jump())
	assert_eq(character.jump_air_jumps_left, 1, "Coyote jump must not consume an air jump.")
	assert_eq(character.jump_coyote_time_left, 0.0, "Coyote time resets after jumping.")
	
	# Jumping a second time right away must consume the air jump (cannot reuse coyote time).
	assert_true(character.jump())
	assert_eq(character.jump_air_jumps_left, 0, "Second jump consumes air jump.")
	assert_false(character.jump(), "No jumps left.")
	
	# Step past coyote window without jumping -> air jump consumed instead.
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
	assert_eq(character.jump_air_jumps_left, 0, "Expired coyote window falls back to air jump.")

func test_jump_buffer() -> void:
	character.simulation_mode = ShortCharacter2D.SimulationMode.MANUAL
	character.motion_mode = CharacterBody2D.MOTION_MODE_GROUNDED
	character.gravity_on = true
	character.jump_on = true
	character.jump_action = &"walk_up"
	character.jump_buffer_time = 0.15
	character.jump_strength_mode = ShortCharacter2D.JumpStrengthMode.VELOCITY
	character.jump_velocity = 400.0
	
	var char_shape := CollisionShape2D.new()
	var char_rect := RectangleShape2D.new()
	char_rect.size = Vector2(20.0, 20.0)
	char_shape.shape = char_rect
	character.add_child(char_shape)
	
	var floor_body := StaticBody2D.new()
	floor_body.position = Vector2(0.0, 22.0)
	var floor_shape := CollisionShape2D.new()
	var floor_rect := RectangleShape2D.new()
	floor_rect.size = Vector2(200.0, 20.0)
	floor_shape.shape = floor_rect
	floor_body.add_child(floor_shape)
	add_child_autofree(floor_body)
	
	await wait_physics_frames(2)
	
	# Press jump while still airborne: buffered for 0.15s.
	var event := InputEventAction.new()
	event.action = &"walk_up"
	event.pressed = true
	character.simulation_mode = ShortCharacter2D.SimulationMode.PHYSICS_PROCESS
	character._unhandled_input(event)
	character.simulation_mode = ShortCharacter2D.SimulationMode.MANUAL
	assert_almost_eq(character.jump_buffer_time_left, 0.15, GConst.ERROR_INTERVAL)
	
	# Land within buffer window -> jumps automatically on landing.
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
#endregion tests
