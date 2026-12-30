extends GutTest


#region variables
var character: ShortCharacter3D
#endregion variables


#region getters
func _get_property_usage(obj: Object, prop_name: StringName) -> int:
	for prop: Dictionary in obj.get_property_list():
		if prop.name == prop_name:
			return prop.usage
	return 0
#endregion getters


#region methods
func _assert_vec3_almost_eq(actual: Vector3, expected: Vector3, error: float = GConst.ERROR_INTERVAL) -> void:
	assert_almost_eq(actual.x, expected.x, error)
	assert_almost_eq(actual.y, expected.y, error)
	assert_almost_eq(actual.z, expected.z, error)

func _add_capsule_shape(body: CollisionObject3D, radius: float = 0.3, height: float = 1.8) -> CollisionShape3D:
	var collider := CollisionShape3D.new()
	var capsule := CapsuleShape3D.new()
	capsule.radius = radius
	capsule.height = height
	collider.shape = capsule
	collider.position = Vector3(0.0, height * 0.5, 0.0)
	body.add_child(collider)
	return collider

func _add_box_shape(body: CollisionObject3D, size := Vector3.ONE) -> CollisionShape3D:
	var collider := CollisionShape3D.new()
	var box := BoxShape3D.new()
	box.size = size
	collider.shape = box
	body.add_child(collider)
	return collider

func _add_floor(pos := Vector3(0.0, -0.5, 0.0), size := Vector3(20.0, 1.0, 20.0)) -> StaticBody3D:
	var floor_body := StaticBody3D.new()
	floor_body.position = pos
	_add_box_shape(floor_body, size)
	add_child_autofree(floor_body)
	return floor_body
#endregion methods


#region virtual
func before_each() -> void:
	character = ShortCharacter3D.new()
	add_child_autofree(character)
	watch_signals(character)

func after_each() -> void:
	Input.action_release(&"walk_left")
	Input.action_release(&"walk_right")
	Input.action_release(&"walk_up")
	Input.action_release(&"walk_down")
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
#endregion virtual


#region tests
func test_initial_values() -> void:
	assert_eq(character.simulation_mode, ShortCharacter3D.SimulationMode.PHYSICS_PROCESS)
	assert_true(character.input_on)
	
	assert_false(character.move_on)
	assert_eq(character.move_speed, 4.0)
	assert_eq(character.move_air_control, 1.0)
	assert_null(character.move_basis_node)
	assert_eq(character.move_forward, &"")
	assert_eq(character.move_back, &"")
	assert_eq(character.move_left, &"")
	assert_eq(character.move_right, &"")
	assert_eq(character.move_up, &"")
	assert_eq(character.move_down, &"")
	
	assert_false(character.move_accel_on)
	assert_eq(character.move_accel_mode, ShortCharacter3D.MoveAccelMode.ACCELERATION)
	assert_eq(character.move_acceleration, 20.0)
	assert_eq(character.move_deceleration, 20.0)
	assert_almost_eq(character.move_accel_time, 0.2, GConst.ERROR_INTERVAL)
	assert_almost_eq(character.move_decel_time, 0.2, GConst.ERROR_INTERVAL)
	
	assert_false(character.move_speed_on)
	assert_eq(character.move_faster, &"")
	assert_eq(character.move_slower, &"")
	assert_eq(character.move_speed_fast, 1.5)
	assert_eq(character.move_speed_slow, 0.5)
	
	assert_false(character.step_on)
	assert_almost_eq(character.step_max_height, 0.3, GConst.ERROR_INTERVAL)
	assert_almost_eq(character.step_probe_distance, 0.25, GConst.ERROR_INTERVAL)
	assert_almost_eq(character.step_min_normal_y, 0.71, GConst.ERROR_INTERVAL)
	
	assert_false(character.gravity_on)
	assert_eq(character.gravity_multiplier, 1.0)
	
	assert_false(character.jump_on)
	assert_eq(character.jump_action, &"")
	assert_eq(character.jump_strength_mode, ShortCharacter3D.JumpStrengthMode.HEIGHT)
	assert_almost_eq(character.jump_velocity, 4.9, GConst.ERROR_INTERVAL)
	assert_almost_eq(character.jump_height, 1.225, GConst.ERROR_INTERVAL)
	assert_eq(character.jump_max_air_jumps, 0)
	assert_eq(character.jump_air_jumps_left, 0)
	assert_eq(character.jump_coyote_time, 0.0)
	assert_eq(character.jump_coyote_time_left, 0.0)
	assert_eq(character.jump_buffer_time, 0.0)
	assert_eq(character.jump_buffer_time_left, 0.0)
	
	assert_false(character.crouch_on)
	assert_eq(character.crouch_action, &"")
	assert_eq(character.crouch_speed_multi, 0.5)
	assert_null(character.crouch_collision_shape)
	assert_null(character.crouch_mesh_instance)
	assert_null(character.crouch_head)
	assert_almost_eq(character.crouch_stand_height, 1.8, GConst.ERROR_INTERVAL)
	assert_almost_eq(character.crouch_height, 1.1, GConst.ERROR_INTERVAL)
	assert_almost_eq(character.crouch_stand_head_y, 1.5, GConst.ERROR_INTERVAL)
	assert_almost_eq(character.crouch_head_y, 0.8, GConst.ERROR_INTERVAL)
	assert_almost_eq(character.crouch_transition_speed, 12.0, GConst.ERROR_INTERVAL)
	assert_false(character.is_crouching)
	
	assert_false(character.climb_on)
	assert_eq(character.climb_speed_multi, 1.0)
	assert_false(character.climb_apply_gravity)
	assert_false(character.is_climbing)
	
	assert_false(character.bob_on)
	assert_eq(character.bob_speed, 0.5)
	assert_null(character.bob_animation_player)
	
	assert_false(character.look_on)
	assert_null(character.look_pivot)
	assert_eq(character.look_sensitivity, Vector2(0.005, 0.005))
	assert_almost_eq(character.look_min_pitch, -PI / 2.0, GConst.ERROR_INTERVAL)
	assert_almost_eq(character.look_max_pitch, PI / 2.0, GConst.ERROR_INTERVAL)
	assert_true(character.look_require_captured_mouse)

func test_initial_method_values() -> void:
	assert_eq(character.get_move_direction(), Vector3.ZERO)
	assert_eq(character.get_move_speed_multi(), 1.0)
	assert_eq(character.get_horizontal_velocity(), Vector3.ZERO)
	assert_eq(character.get_horizontal_speed(), 0.0)
	assert_almost_eq(character.get_jump_speed(), 4.9, GConst.ERROR_INTERVAL)
	assert_false(character.can_jump())
	assert_true(character.can_stand_up())
	assert_false(character.is_partially_crouched())
	assert_eq(character.calculate_velocity(Vector3.ZERO, 0.1), Vector3.ZERO)
	assert_eq(character._get_configuration_warnings(), PackedStringArray([]))

func test_move_and_accel_setters() -> void:
	character.move_speed = -10.0
	assert_eq(character.move_speed, 0.0)
	character.move_air_control = -0.5
	assert_eq(character.move_air_control, 0.0)
	character.move_air_control = 2.0
	assert_eq(character.move_air_control, 1.0)
	
	character.move_acceleration = -5.0
	assert_eq(character.move_acceleration, 0.0)
	assert_eq(character.move_accel_time, 0.0)
	character.move_deceleration = -5.0
	assert_eq(character.move_deceleration, 0.0)
	assert_eq(character.move_decel_time, 0.0)
	character.move_accel_time = -1.0
	assert_eq(character.move_accel_time, 0.0)
	assert_eq(character.move_acceleration, INF)
	character.move_decel_time = -1.0
	assert_eq(character.move_decel_time, 0.0)
	assert_eq(character.move_deceleration, INF)
	
	character.step_max_height = -1.0
	assert_eq(character.step_max_height, 0.0)
	character.step_probe_distance = -1.0
	assert_eq(character.step_probe_distance, 0.0)
	character.step_min_normal_y = -0.5
	assert_eq(character.step_min_normal_y, 0.0)
	character.step_min_normal_y = 2.0
	assert_eq(character.step_min_normal_y, 1.0)
	
	character.move_speed = 4.0
	character.move_acceleration = 8.0
	assert_almost_eq(character.move_accel_time, 0.5, GConst.ERROR_INTERVAL)
	character.move_accel_time = 0.25
	assert_almost_eq(character.move_acceleration, 16.0, GConst.ERROR_INTERVAL)
	
	character.move_deceleration = 2.0
	assert_almost_eq(character.move_decel_time, 2.0, GConst.ERROR_INTERVAL)
	character.move_decel_time = 0.5
	assert_almost_eq(character.move_deceleration, 8.0, GConst.ERROR_INTERVAL)
	
	character.move_acceleration = 0.0
	assert_eq(character.move_accel_time, INF)
	character.move_accel_time = 0.0
	assert_eq(character.move_acceleration, INF)
	character.move_deceleration = 0.0
	assert_eq(character.move_decel_time, INF)
	character.move_decel_time = 0.0
	assert_eq(character.move_deceleration, INF)
	
	character.move_accel_mode = ShortCharacter3D.MoveAccelMode.ACCELERATION
	character.move_acceleration = 10.0
	character.move_deceleration = 5.0
	character.move_speed = 10.0
	assert_almost_eq(character.move_accel_time, 1.0, GConst.ERROR_INTERVAL)
	assert_almost_eq(character.move_decel_time, 2.0, GConst.ERROR_INTERVAL)
	
	character.move_accel_mode = ShortCharacter3D.MoveAccelMode.TIME
	character.move_accel_time = 0.2
	character.move_decel_time = 0.4
	character.move_speed = 8.0
	assert_almost_eq(character.move_acceleration, 40.0, GConst.ERROR_INTERVAL)
	assert_almost_eq(character.move_deceleration, 20.0, GConst.ERROR_INTERVAL)

func test_gravity_and_jump_setters() -> void:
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
	
	character.jump_height = 4.9
	assert_almost_eq(character.jump_velocity, 9.8, GConst.ERROR_INTERVAL)
	character.jump_velocity = 4.9
	assert_almost_eq(character.jump_height, 1.225, GConst.ERROR_INTERVAL)
	
	character.jump_strength_mode = ShortCharacter3D.JumpStrengthMode.HEIGHT
	character.jump_height = 1.225
	character.gravity_multiplier = 4.0
	assert_almost_eq(character.jump_height, 1.225, GConst.ERROR_INTERVAL)
	assert_almost_eq(character.jump_velocity, 9.8, GConst.ERROR_INTERVAL)
	
	character.jump_strength_mode = ShortCharacter3D.JumpStrengthMode.VELOCITY
	character.gravity_multiplier = 1.0
	character.jump_velocity = 9.8
	character.gravity_multiplier = 4.0
	assert_almost_eq(character.jump_velocity, 9.8, GConst.ERROR_INTERVAL)
	assert_almost_eq(character.jump_height, 1.225, GConst.ERROR_INTERVAL)
	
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

func test_crouch_climb_bob_look_setters() -> void:
	character.crouch_speed_multi = -1.0
	assert_eq(character.crouch_speed_multi, 0.0)
	character.crouch_stand_height = -1.0
	assert_eq(character.crouch_stand_height, 0.0)
	assert_eq(character.crouch_height, 0.0)
	character.crouch_stand_height = 2.0
	character.crouch_height = 3.0
	assert_eq(character.crouch_height, 2.0)
	character.crouch_height = -1.0
	assert_eq(character.crouch_height, 0.0)
	character.crouch_transition_speed = -5.0
	assert_eq(character.crouch_transition_speed, 0.0)
	
	character.climb_speed_multi = -1.0
	assert_eq(character.climb_speed_multi, 0.0)
	character.bob_speed = -1.0
	assert_eq(character.bob_speed, 0.0)
	
	character.look_min_pitch = 0.5
	character.look_max_pitch = -0.5
	assert_eq(character.look_max_pitch, 0.5)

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
	assert_almost_eq(character.property_get_revert(&"jump_height"), 1.225, GConst.ERROR_INTERVAL)
	
	character.move_accel_mode = ShortCharacter3D.MoveAccelMode.ACCELERATION
	character.move_speed = 8.0
	assert_almost_eq(character.property_get_revert(&"move_accel_time"), 0.4, GConst.ERROR_INTERVAL)
	character.move_accel_mode = ShortCharacter3D.MoveAccelMode.TIME
	assert_almost_eq(character.property_get_revert(&"move_accel_time"), 0.2, GConst.ERROR_INTERVAL)
	
	character.jump_strength_mode = ShortCharacter3D.JumpStrengthMode.VELOCITY
	character.gravity_multiplier = 2.0
	assert_almost_eq(character.property_get_revert(&"jump_height"), 0.6125, GConst.ERROR_INTERVAL)
	character.jump_strength_mode = ShortCharacter3D.JumpStrengthMode.HEIGHT
	assert_almost_eq(character.property_get_revert(&"jump_height"), 1.225, GConst.ERROR_INTERVAL)

func test_scene_serialization_preserves_modes() -> void:
	character.move_accel_mode = ShortCharacter3D.MoveAccelMode.TIME
	character.move_speed = 8.0
	character.move_accel_time = 0.2
	
	character.jump_strength_mode = ShortCharacter3D.JumpStrengthMode.VELOCITY
	character.gravity_multiplier = 2.0
	character.jump_velocity = 4.9
	
	var packed := PackedScene.new()
	assert_eq(packed.pack(character), OK)
	var copy := packed.instantiate() as ShortCharacter3D
	add_child_autofree(copy)
	
	assert_eq(copy.move_accel_mode, ShortCharacter3D.MoveAccelMode.TIME)
	assert_eq(copy.move_speed, 8.0)
	assert_almost_eq(copy.move_accel_time, 0.2, GConst.ERROR_INTERVAL)
	assert_almost_eq(copy.move_acceleration, 40.0, GConst.ERROR_INTERVAL)
	
	assert_eq(copy.jump_strength_mode, ShortCharacter3D.JumpStrengthMode.VELOCITY)
	assert_eq(copy.gravity_multiplier, 2.0)
	assert_almost_eq(copy.jump_velocity, 4.9, GConst.ERROR_INTERVAL)

func test_get_move_direction() -> void:
	character.move_forward = &"walk_up"
	character.move_back = &"walk_down"
	character.move_left = &"walk_left"
	character.move_right = &"walk_right"
	
	# Horizontal + canceling + diagonal normalization.
	character.motion_mode = CharacterBody3D.MOTION_MODE_FLOATING
	Input.action_press(&"walk_up")
	_assert_vec3_almost_eq(character.get_move_direction(), Vector3.FORWARD)
	Input.action_press(&"walk_right")
	_assert_vec3_almost_eq(character.get_move_direction(), (Vector3.FORWARD + Vector3.RIGHT).normalized())
	Input.action_press(&"walk_down")
	_assert_vec3_almost_eq(character.get_move_direction(), Vector3.RIGHT)
	Input.action_press(&"walk_left")
	_assert_vec3_almost_eq(character.get_move_direction(), Vector3.ZERO)
	Input.action_release(&"walk_left")
	Input.action_release(&"walk_right")
	Input.action_release(&"walk_up")
	Input.action_release(&"walk_down")
	
	# Vertical actions & rotated move_basis_node in floating mode.
	character.move_forward = &""
	character.move_back = &""
	character.move_up = &"walk_up"
	character.move_down = &"walk_down"
	Input.action_press(&"walk_up", 0.5)
	_assert_vec3_almost_eq(character.get_move_direction(), Vector3(0.0, 0.5, 0.0))
	Input.action_press(&"walk_right")
	_assert_vec3_almost_eq(character.get_move_direction(), Vector3(1.0, 0.5, 0.0).normalized())
	Input.action_release(&"walk_up")
	Input.action_release(&"walk_right")
	
	var basis_ref := Node3D.new()
	add_child_autofree(basis_ref)
	basis_ref.rotation = Vector3(-PI / 2.0, 0.0, 0.0)
	character.move_basis_node = basis_ref
	character.move_up = &""
	character.move_down = &""
	character.move_forward = &"walk_up"
	character.move_back = &"walk_down"
	Input.action_press(&"walk_up")
	_assert_vec3_almost_eq(character.get_move_direction(), Vector3.DOWN)
	Input.action_release(&"walk_up")
	character.move_basis_node = null
	
	# Grounded mode ignores move_up/down and transforms by character yaw.
	character.motion_mode = CharacterBody3D.MOTION_MODE_GROUNDED
	character.move_forward = &""
	character.move_back = &""
	character.move_up = &"walk_up"
	character.move_down = &"walk_down"
	Input.action_press(&"walk_up")
	_assert_vec3_almost_eq(character.get_move_direction(), Vector3.ZERO)
	Input.action_release(&"walk_up")
	
	character.move_up = &""
	character.move_down = &""
	character.move_forward = &"walk_up"
	character.move_back = &"walk_down"
	character.rotate_y(-PI / 2.0)
	Input.action_press(&"walk_up")
	_assert_vec3_almost_eq(character.get_move_direction(), Vector3.RIGHT)
	
	# move_basis_node overrides orientation, including -45 deg and -90 deg camera pitch.
	basis_ref.rotation = Vector3(0.0, PI, 0.0)
	character.move_basis_node = basis_ref
	_assert_vec3_almost_eq(character.get_move_direction(), Vector3.BACK)
	basis_ref.rotation = Vector3(-PI / 4.0, 0.0, 0.0)
	_assert_vec3_almost_eq(character.get_move_direction(), Vector3.FORWARD)
	basis_ref.rotation = Vector3(-PI / 2.0, 0.0, 0.0)
	_assert_vec3_almost_eq(character.get_move_direction(), Vector3.FORWARD)
	character.move_basis_node = null
	character.rotation = Vector3.ZERO
	
	# Climbing maps forward/back to up_direction / -up_direction.
	character.climb_on = true
	character.is_climbing = true
	_assert_vec3_almost_eq(character.get_move_direction(), Vector3.UP)
	Input.action_release(&"walk_up")
	Input.action_press(&"walk_down")
	_assert_vec3_almost_eq(character.get_move_direction(), Vector3.DOWN)
	Input.action_release(&"walk_down")
	character.climb_on = false
	character.is_climbing = false
	
	# Custom up_direction (wall-running + climbing along custom up).
	character.up_direction = Vector3.RIGHT
	Input.action_press(&"walk_right")
	_assert_vec3_almost_eq(character.get_move_direction(), Vector3.DOWN)
	Input.action_release(&"walk_right")
	character.climb_on = true
	character.is_climbing = true
	Input.action_press(&"walk_up")
	_assert_vec3_almost_eq(character.get_move_direction(), Vector3.RIGHT)
	Input.action_release(&"walk_up")
	character.climb_on = false
	character.is_climbing = false
	character.up_direction = Vector3.UP
	
	# input_on = false zeroes input.
	Input.action_press(&"walk_up")
	character.input_on = false
	_assert_vec3_almost_eq(character.get_move_direction(), Vector3.ZERO)
	character.input_on = true
	Input.action_release(&"walk_up")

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
	
	# Crouch suppresses move_faster and applies crouch_speed_multi.
	character.crouch_on = true
	character.is_crouching = true
	Input.action_press(&"walk_up")
	assert_eq(character.get_move_speed_multi(), 0.5)
	Input.action_press(&"walk_down")
	assert_almost_eq(character.get_move_speed_multi(), 0.25, GConst.ERROR_INTERVAL)
	Input.action_release(&"walk_up")
	Input.action_release(&"walk_down")
	character.crouch_on = false
	character.is_crouching = false
	
	# Climb speed multiplier applies while climbing.
	character.climb_on = true
	character.climb_speed_multi = 0.75
	character.is_climbing = true
	assert_almost_eq(character.get_move_speed_multi(), 0.75, GConst.ERROR_INTERVAL)
	
	# input_on = false ignores speed modifier actions while keeping crouch/climb multipliers.
	character.input_on = false
	Input.action_press(&"walk_up")
	assert_almost_eq(character.get_move_speed_multi(), 0.75, GConst.ERROR_INTERVAL)
	character.crouch_on = true
	character.is_crouching = true
	assert_almost_eq(character.get_move_speed_multi(), 0.375, GConst.ERROR_INTERVAL)
	character.input_on = true
	Input.action_release(&"walk_up")
	
	# Non-existent actions are safely ignored without InputMap errors.
	character.is_crouching = false
	character.move_faster = &"nonexistent_fast"
	character.move_slower = &"nonexistent_slow"
	assert_almost_eq(character.get_move_speed_multi(), 0.75, GConst.ERROR_INTERVAL)

func test_get_horizontal_velocity_and_speed() -> void:
	character.velocity = Vector3(3.0, 50.0, -4.0)
	_assert_vec3_almost_eq(character.get_horizontal_velocity(), Vector3(3.0, 0.0, -4.0))
	assert_almost_eq(character.get_horizontal_speed(), 5.0, GConst.ERROR_INTERVAL)
	
	character.up_direction = Vector3.RIGHT
	character.velocity = Vector3(12.0, 3.0, 4.0)
	_assert_vec3_almost_eq(character.get_horizontal_velocity(), Vector3(0.0, 3.0, 4.0))
	assert_almost_eq(character.get_horizontal_speed(), 5.0, GConst.ERROR_INTERVAL)

func test_get_jump_speed() -> void:
	character.jump_strength_mode = ShortCharacter3D.JumpStrengthMode.HEIGHT
	character.jump_height = 4.9
	assert_almost_eq(character.get_jump_speed(), 9.8, GConst.ERROR_INTERVAL)
	
	character.gravity_multiplier = 0.0
	assert_eq(character.get_jump_speed(), 0.0)
	
	character.jump_strength_mode = ShortCharacter3D.JumpStrengthMode.VELOCITY
	character.jump_velocity = 6.5
	assert_eq(character.get_jump_speed(), 6.5)

func test_get_jump_speed_with_area_gravity() -> void:
	character.simulation_mode = ShortCharacter3D.SimulationMode.MANUAL
	character.gravity_multiplier = 1.0
	_add_capsule_shape(character)
	
	var area := Area3D.new()
	area.gravity_space_override = Area3D.SPACE_OVERRIDE_REPLACE
	area.gravity_point = false
	area.gravity_direction = Vector3.DOWN
	area.gravity = 4.9
	_add_box_shape(area, Vector3(10.0, 10.0, 10.0))
	add_child_autofree(area)
	
	await wait_physics_frames(2)
	character.move_and_slide()
	await wait_physics_frames(2)
	assert_almost_eq(character.get_gravity().y, -4.9, GConst.ERROR_INTERVAL)
	
	character.jump_strength_mode = ShortCharacter3D.JumpStrengthMode.HEIGHT
	character.jump_height = 1.225
	assert_almost_eq(character.get_jump_speed(), sqrt(2.0 * 4.9 * 1.225), GConst.ERROR_INTERVAL * 100.0)
	
	character.jump_strength_mode = ShortCharacter3D.JumpStrengthMode.VELOCITY
	character.jump_velocity = 4.9
	assert_almost_eq(character.get_jump_speed(), 4.9, GConst.ERROR_INTERVAL)

func test_can_jump_and_jump() -> void:
	assert_false(character.can_jump())
	assert_false(character.jump())
	assert_signal_not_emitted(character, &"jumped")
	
	character.jump_on = false
	character.jump_max_air_jumps = 2
	character.jump_strength_mode = ShortCharacter3D.JumpStrengthMode.VELOCITY
	character.jump_velocity = 5.0
	character.velocity = Vector3(2.0, -3.0, -1.0)
	
	assert_true(character.can_jump())
	assert_true(character.jump())
	assert_signal_emitted(character, &"jumped")
	assert_eq(character.jump_air_jumps_left, 1)
	_assert_vec3_almost_eq(character.velocity, Vector3(2.0, 5.0, -1.0))
	
	# Climbing disables jumping.
	character.climb_on = true
	character.is_climbing = true
	assert_false(character.can_jump())
	assert_false(character.jump())
	assert_eq(character.jump_air_jumps_left, 1, "Failed jump while climbing must not consume air jumps.")
	character.climb_on = false
	character.is_climbing = false
	
	assert_true(character.jump())
	assert_eq(character.jump_air_jumps_left, 0)
	assert_false(character.can_jump())
	assert_false(character.jump())
	
	character.jump_air_jumps_left = 1
	character.up_direction = Vector3.RIGHT
	character.velocity = Vector3(-4.0, 2.0, 3.0)
	assert_true(character.jump())
	_assert_vec3_almost_eq(character.velocity, Vector3(5.0, 2.0, 3.0))

func test_jump_virtual_overrides() -> void:
	var custom := CustomJumpCharacter3D.new()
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
	character.motion_mode = CharacterBody3D.MOTION_MODE_FLOATING
	assert_eq(character.calculate_velocity(Vector3(1.0, -2.0, 3.0), 0.1, Vector3.RIGHT, 2.0), Vector3(1.0, -2.0, 3.0))
	
	character.gravity_on = true
	character.gravity_multiplier = 2.0
	_assert_vec3_almost_eq(character.calculate_velocity(Vector3.ZERO, 0.1, Vector3.ZERO, 1.0), Physics.get_default_gravity_3d() * 2.0 * 0.1)
	_assert_vec3_almost_eq(character.calculate_velocity(Vector3.ZERO, 0.0, Vector3.ZERO, 1.0), Vector3.ZERO)
	character.gravity_on = false
	
	character.move_on = true
	_assert_vec3_almost_eq(character.calculate_velocity(Vector3.ZERO, 0.1, Vector3.FORWARD, 2.0), Vector3(0.0, 0.0, -8.0))
	
	character.move_accel_on = true
	character.move_acceleration = 20.0
	character.move_deceleration = 10.0
	_assert_vec3_almost_eq(character.calculate_velocity(Vector3.ZERO, 0.1, Vector3.RIGHT, 1.0), Vector3(2.0, 0.0, 0.0))
	_assert_vec3_almost_eq(character.calculate_velocity(Vector3(2.0, 0.0, 0.0), 0.1, Vector3.LEFT, 1.0), Vector3.ZERO)
	_assert_vec3_almost_eq(character.calculate_velocity(Vector3(4.0, 0.0, 0.0), 0.1, Vector3.ZERO, 1.0), Vector3(3.0, 0.0, 0.0))
	_assert_vec3_almost_eq(character.calculate_velocity(Vector3(1.5, 0.0, 0.0), 0.0, Vector3.RIGHT, 1.0), Vector3(1.5, 0.0, 0.0))
	
	character.move_accel_time = 0.0
	_assert_vec3_almost_eq(character.calculate_velocity(Vector3.ZERO, 0.0, Vector3.RIGHT, 1.0), Vector3(4.0, 0.0, 0.0))

func test_calculate_velocity_grounded() -> void:
	character.motion_mode = CharacterBody3D.MOTION_MODE_GROUNDED
	character.gravity_on = true
	character.move_on = true
	
	var expected_y: float = Physics.get_default_gravity_3d().y * 0.1
	_assert_vec3_almost_eq(character.calculate_velocity(Vector3(0.0, 2.0, 0.0), 0.1, Vector3.FORWARD, 1.0), Vector3(0.0, 2.0 + expected_y, -4.0))
	_assert_vec3_almost_eq(character.calculate_velocity(Vector3(0.0, 2.0, -4.0), 0.1, Vector3.ZERO, 1.0), Vector3(0.0, 2.0 + expected_y, 0.0))
	
	# Air control scales acceleration & deceleration when airborne.
	character.move_accel_on = true
	character.move_acceleration = 20.0
	character.move_deceleration = 10.0
	character.move_air_control = 0.5
	assert_false(character.is_on_floor())
	_assert_vec3_almost_eq(character.calculate_velocity(Vector3(0.0, 2.0, 0.0), 0.1, Vector3.RIGHT, 1.0), Vector3(1.0, 2.0 + expected_y, 0.0), GConst.ERROR_INTERVAL * 10.0)
	_assert_vec3_almost_eq(character.calculate_velocity(Vector3(4.0, 2.0, 0.0), 0.1, Vector3.ZERO, 1.0), Vector3(3.5, 2.0 + expected_y, 0.0), GConst.ERROR_INTERVAL * 10.0)
	
	# Custom up_direction.
	character.gravity_on = false
	character.move_accel_on = false
	character.up_direction = Vector3.RIGHT
	_assert_vec3_almost_eq(character.calculate_velocity(Vector3(-1.5, 0.0, 0.0), 0.1, Vector3.FORWARD, 1.0), Vector3(-1.5, 0.0, -4.0))
	
	# INF accel rate with zero air_control must not produce NAN.
	character.up_direction = Vector3.UP
	character.move_accel_on = true
	character.move_accel_time = 0.0
	character.move_air_control = 0.0
	_assert_vec3_almost_eq(character.calculate_velocity(Vector3(1.0, 2.0, 0.0), 0.1, Vector3.RIGHT, 1.0), Vector3(1.0, 2.0, 0.0))

func test_calculate_velocity_climbing() -> void:
	character.motion_mode = CharacterBody3D.MOTION_MODE_GROUNDED
	character.gravity_on = true
	character.move_on = true
	character.climb_on = true
	character.is_climbing = true
	character.move_air_control = 0.25
	character.move_accel_on = true
	character.move_acceleration = 20.0
	character.move_deceleration = 10.0
	
	_assert_vec3_almost_eq(character.calculate_velocity(Vector3.ZERO, 0.1, Vector3.UP, 1.0), Vector3(0.0, 2.0, 0.0))
	_assert_vec3_almost_eq(character.calculate_velocity(Vector3(0.0, 4.0, 0.0), 0.1, Vector3.ZERO, 1.0), Vector3(0.0, 3.0, 0.0))
	
	character.climb_apply_gravity = true
	character.move_on = false
	_assert_vec3_almost_eq(character.calculate_velocity(Vector3.ZERO, 0.1, Vector3.ZERO, 1.0), Physics.get_default_gravity_3d() * 0.1)

func test_apply_look() -> void:
	var pivot := Node3D.new()
	character.add_child(pivot)
	character.look_pivot = pivot
	character.look_sensitivity = Vector2(0.01, 0.02)
	character.look_min_pitch = -0.5
	character.look_max_pitch = 0.5
	
	character.apply_look(Vector2(100.0, -10.0))
	assert_eq(character.rotation.y, 0.0)
	assert_eq(pivot.rotation.x, 0.0)
	
	character.look_on = true
	character.apply_look(Vector2(50.0, -10.0))
	assert_almost_eq(character.rotation.y, -0.5, GConst.ERROR_INTERVAL)
	assert_almost_eq(pivot.rotation.x, 0.2, GConst.ERROR_INTERVAL)
	
	character.apply_look(Vector2(0.0, -1000.0))
	assert_almost_eq(pivot.rotation.x, 0.5, GConst.ERROR_INTERVAL)
	character.apply_look(Vector2(0.0, 1000.0))
	assert_almost_eq(pivot.rotation.x, -0.5, GConst.ERROR_INTERVAL)
	
	character.look_pivot = null
	character.apply_look(Vector2(10.0, 10.0))
	assert_almost_eq(character.rotation.y, -0.6, GConst.ERROR_INTERVAL)
	
	character.look_pivot = pivot
	character.rotation = Vector3.ZERO
	var motion := InputEventMouseMotion.new()
	motion.screen_relative = Vector2(10.0, 0.0)
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	character._unhandled_input(motion)
	assert_eq(character.rotation.y, 0.0)
	
	character.look_require_captured_mouse = false
	character._unhandled_input(motion)
	assert_almost_eq(character.rotation.y, -0.1, GConst.ERROR_INTERVAL)
	
	character.look_require_captured_mouse = true
	character.rotation = Vector3.ZERO
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	character._unhandled_input(motion)
	assert_almost_eq(character.rotation.y, -0.1, GConst.ERROR_INTERVAL)
	
	character.input_on = false
	character._unhandled_input(motion)
	assert_almost_eq(character.rotation.y, -0.1, GConst.ERROR_INTERVAL)
	character.input_on = true
	
	character.simulation_mode = ShortCharacter3D.SimulationMode.MANUAL
	character._unhandled_input(motion)
	assert_almost_eq(character.rotation.y, -0.1, GConst.ERROR_INTERVAL)

func test_simulate_bob() -> void:
	character.bob_on = true
	character.simulate_bob()
	
	var anim_player := AnimationPlayer.new()
	character.add_child(anim_player)
	character.bob_animation_player = anim_player
	character.bob_speed = 0.5
	character.move_on = true
	character.gravity_on = true
	_add_capsule_shape(character)
	_add_floor()
	await wait_physics_frames(2)
	
	character.simulate_movement(1.0 / 60.0, Vector3.FORWARD, 1.0)
	assert_true(character.is_on_floor())
	character.simulate_bob()
	assert_almost_eq(anim_player.speed_scale, 2.0, GConst.ERROR_INTERVAL * 100.0)
	
	character.climb_on = true
	character.is_climbing = true
	character.simulate_bob()
	assert_eq(anim_player.speed_scale, 0.0)
	character.climb_on = false
	character.is_climbing = false
	
	character.simulate_movement(1.0 / 60.0, Vector3.ZERO, 1.0)
	character.simulate_bob()
	assert_eq(anim_player.speed_scale, 0.0)
	
	character.position = Vector3(0.0, 5.0, 0.0)
	character.simulate_movement(1.0 / 60.0, Vector3.FORWARD, 1.0)
	assert_false(character.is_on_floor())
	character.simulate_bob()
	assert_eq(anim_player.speed_scale, 0.0)
	
	character.bob_on = false
	character.simulate_bob()
	assert_eq(anim_player.speed_scale, 0.0)

func test_simulation_modes() -> void:
	character.motion_mode = CharacterBody3D.MOTION_MODE_FLOATING
	character.move_on = true
	character.move_right = &"walk_right"
	Input.action_press(&"walk_right")
	
	character.simulation_mode = ShortCharacter3D.SimulationMode.PHYSICS_PROCESS
	character._process(0.1)
	assert_eq(character.position, Vector3.ZERO)
	character._physics_process(0.1)
	var after_physics_x: float = character.position.x
	assert_gt(after_physics_x, 0.0)
	
	character.simulation_mode = ShortCharacter3D.SimulationMode.PROCESS
	character._physics_process(0.1)
	assert_eq(character.position.x, after_physics_x)
	character._process(0.1)
	var after_process_x: float = character.position.x
	assert_gt(after_process_x, after_physics_x)
	
	character.simulation_mode = ShortCharacter3D.SimulationMode.MANUAL
	character._physics_process(0.1)
	character._process(0.1)
	assert_eq(character.position.x, after_process_x)

func test_simulate_movement_and_jump_input() -> void:
	character.simulation_mode = ShortCharacter3D.SimulationMode.PHYSICS_PROCESS
	character.motion_mode = CharacterBody3D.MOTION_MODE_GROUNDED
	character.move_on = true
	character.jump_on = true
	character.jump_action = &"walk_up"
	character.jump_max_air_jumps = 1
	character.jump_strength_mode = ShortCharacter3D.JumpStrengthMode.VELOCITY
	character.jump_velocity = 5.0
	
	var event := InputEventAction.new()
	event.action = &"walk_up"
	event.pressed = true
	character._unhandled_input(event)
	assert_signal_emitted(character, &"jump_pressed")
	
	var delta: float = get_physics_process_delta_time()
	character.simulate_movement(delta, Vector3.FORWARD, 1.0)
	assert_signal_emitted(character, &"jumped")
	assert_eq(character.jump_air_jumps_left, 0)
	_assert_vec3_almost_eq(character.velocity, Vector3(0.0, 5.0, -4.0))
	_assert_vec3_almost_eq(character.position, Vector3(0.0, 5.0 * delta, -4.0 * delta))
	
	character.input_on = false
	character.jump_air_jumps_left = 1
	character._unhandled_input(event)
	assert_signal_emit_count(character, &"jump_pressed", 1)
	character.input_on = true
	
	character.simulation_mode = ShortCharacter3D.SimulationMode.MANUAL
	character._unhandled_input(event)
	assert_signal_emit_count(character, &"jump_pressed", 1)
	character.simulate_movement(delta, Vector3.ZERO, 1.0)
	assert_signal_emit_count(character, &"jumped", 1)
	
	character.simulation_mode = ShortCharacter3D.SimulationMode.PHYSICS_PROCESS
	character.jump_action = &"nonexistent_jump"
	character._unhandled_input(event)
	assert_signal_emit_count(character, &"jump_pressed", 1)
	character.jump_action = &"walk_up"

func test_jump_on_toggled_off_clears_queued_jump() -> void:
	character.simulation_mode = ShortCharacter3D.SimulationMode.PHYSICS_PROCESS
	character.motion_mode = CharacterBody3D.MOTION_MODE_GROUNDED
	character.jump_on = true
	character.jump_action = &"walk_up"
	character.jump_max_air_jumps = 1
	
	var event := InputEventAction.new()
	event.action = &"walk_up"
	event.pressed = true
	character._unhandled_input(event)
	
	character.jump_on = false
	character.simulate_movement(0.016, Vector3.ZERO, 1.0)
	character.jump_on = true
	character.simulate_movement(0.016, Vector3.ZERO, 1.0)
	assert_signal_not_emitted(character, &"jumped")

func test_floor_landing_refreshes_air_jumps() -> void:
	character.simulation_mode = ShortCharacter3D.SimulationMode.MANUAL
	character.motion_mode = CharacterBody3D.MOTION_MODE_GROUNDED
	character.gravity_on = true
	character.jump_on = true
	character.jump_max_air_jumps = 2
	character.jump_air_jumps_left = 0
	
	_add_capsule_shape(character)
	_add_floor()
	await wait_physics_frames(2)
	
	character.simulate_movement(1.0 / 60.0, Vector3.ZERO, 1.0)
	assert_true(character.is_on_floor())
	assert_eq(character.jump_air_jumps_left, 2)
	assert_true(character.jump())
	assert_eq(character.jump_air_jumps_left, 2)

func test_coyote_time() -> void:
	character.simulation_mode = ShortCharacter3D.SimulationMode.MANUAL
	character.motion_mode = CharacterBody3D.MOTION_MODE_GROUNDED
	character.gravity_on = true
	character.jump_on = true
	character.jump_coyote_time = 0.15
	character.jump_max_air_jumps = 1
	
	_add_capsule_shape(character)
	var floor_body := _add_floor(Vector3(0.0, -0.5, 0.0), Vector3(2.0, 1.0, 2.0))
	await wait_physics_frames(2)
	
	character.simulate_movement(1.0 / 60.0, Vector3.ZERO, 1.0)
	assert_true(character.is_on_floor())
	assert_almost_eq(character.jump_coyote_time_left, 0.15, GConst.ERROR_INTERVAL)
	
	floor_body.position = Vector3(50.0, -0.5, 0.0)
	await wait_physics_frames(1)
	character.simulate_movement(0.05, Vector3.ZERO, 1.0)
	assert_false(character.is_on_floor())
	assert_true(character.can_jump())
	assert_true(character.jump())
	assert_eq(character.jump_air_jumps_left, 1)
	assert_eq(character.jump_coyote_time_left, 0.0)
	
	assert_true(character.jump())
	assert_eq(character.jump_air_jumps_left, 0)
	assert_false(character.jump())
	
	floor_body.position = Vector3(0.0, -0.5, 0.0)
	character.position = Vector3.ZERO
	character.velocity = Vector3.ZERO
	await wait_physics_frames(1)
	character.simulate_movement(1.0 / 60.0, Vector3.ZERO, 1.0)
	floor_body.position = Vector3(50.0, -0.5, 0.0)
	await wait_physics_frames(1)
	character.simulate_movement(0.2, Vector3.ZERO, 1.0)
	assert_eq(character.jump_coyote_time_left, 0.0)
	assert_true(character.jump())
	assert_eq(character.jump_air_jumps_left, 0)

func test_jump_buffer() -> void:
	character.simulation_mode = ShortCharacter3D.SimulationMode.MANUAL
	character.motion_mode = CharacterBody3D.MOTION_MODE_GROUNDED
	character.gravity_on = true
	character.jump_on = true
	character.jump_action = &"walk_up"
	character.jump_buffer_time = 0.15
	character.jump_strength_mode = ShortCharacter3D.JumpStrengthMode.VELOCITY
	character.jump_velocity = 5.0
	
	_add_capsule_shape(character)
	_add_floor(Vector3(0.0, -0.53, 0.0))
	await wait_physics_frames(2)
	
	var event := InputEventAction.new()
	event.action = &"walk_up"
	event.pressed = true
	character.simulation_mode = ShortCharacter3D.SimulationMode.PHYSICS_PROCESS
	character._unhandled_input(event)
	character.simulation_mode = ShortCharacter3D.SimulationMode.MANUAL
	assert_almost_eq(character.jump_buffer_time_left, 0.15, GConst.ERROR_INTERVAL)
	
	character.velocity = Vector3(0.0, -3.0, 0.0)
	character.simulate_movement(0.05, Vector3.ZERO, 1.0)
	assert_signal_emitted(character, &"jumped")
	assert_eq(character.jump_buffer_time_left, 0.0)
	
	character.position = Vector3(0.0, 2.0, 0.0)
	character.velocity = Vector3.ZERO
	character.simulate_movement(1.0 / 60.0, Vector3.ZERO, 1.0)
	character.simulation_mode = ShortCharacter3D.SimulationMode.PHYSICS_PROCESS
	character._unhandled_input(event)
	character.simulation_mode = ShortCharacter3D.SimulationMode.MANUAL
	character.simulate_movement(0.2, Vector3.ZERO, 1.0)
	assert_eq(character.jump_buffer_time_left, 0.0)
	character.position = Vector3(0.0, 0.02, 0.0)
	character.velocity = Vector3(0.0, -3.0, 0.0)
	character.simulate_movement(0.05, Vector3.ZERO, 1.0)
	assert_signal_emit_count(character, &"jumped", 1)

func test_crouch_and_can_stand_up() -> void:
	var shared_capsule := CapsuleShape3D.new()
	shared_capsule.radius = 0.3
	shared_capsule.height = 1.8
	var collider := CollisionShape3D.new()
	collider.shape = shared_capsule
	collider.position = Vector3(0.0, 0.9, 0.0)
	character.add_child(collider)
	
	var mesh_instance := MeshInstance3D.new()
	var capsule_mesh := CapsuleMesh.new()
	capsule_mesh.radius = 0.3
	capsule_mesh.height = 1.8
	mesh_instance.mesh = capsule_mesh
	mesh_instance.position = Vector3(0.0, 0.9, 0.0)
	character.add_child(mesh_instance)
	
	var head := Marker3D.new()
	head.position = Vector3(0.0, 1.5, 0.0)
	character.add_child(head)
	
	character.crouch_on = false
	character.simulate_crouch(0.5, true)
	assert_false(character.is_crouching)
	assert_signal_not_emitted(character, &"crouch_changed")
	
	character.crouch_on = true
	character.crouch_action = &"walk_down"
	character.crouch_collision_shape = collider
	character.crouch_mesh_instance = mesh_instance
	character.crouch_head = head
	character.crouch_stand_height = 1.8
	character.crouch_height = 1.1
	character.crouch_stand_head_y = 1.5
	character.crouch_head_y = 0.8
	character.crouch_transition_speed = 100.0
	
	var ceiling := _add_floor(Vector3(0.0, 1.45, 0.0), Vector3(4.0, 0.5, 4.0))
	await wait_physics_frames(2)
	
	character.simulate_crouch(0.5, true)
	assert_true(character.is_crouching)
	assert_signal_emitted_with_parameters(character, &"crouch_changed", [true])
	assert_lt((collider.shape as CapsuleShape3D).height, 1.2)
	assert_almost_eq(shared_capsule.height, 1.8, GConst.ERROR_INTERVAL, "Shared shape resource must not be mutated.")
	assert_lt((mesh_instance.mesh as CapsuleMesh).height, 1.2)
	assert_lt(head.position.y, 0.9)
	assert_false(character.can_stand_up())
	
	character.simulate_crouch(0.5, false)
	assert_true(character.is_crouching)
	assert_true(character.is_partially_crouched())
	
	ceiling.position = Vector3(50.0, 1.45, 0.0)
	await wait_physics_frames(1)
	assert_true(character.can_stand_up())
	character.simulate_crouch(0.5, false)
	assert_false(character.is_crouching)
	assert_signal_emitted_with_parameters(character, &"crouch_changed", [false])
	assert_gt((collider.shape as CapsuleShape3D).height, 1.7)
	assert_gt(head.position.y, 1.4)
	
	# Radius * 2 minimum height clamp & live input via simulation_mode.
	character.crouch_height = 0.2
	Input.action_press(&"walk_down")
	character.simulate_movement(0.5, Vector3.ZERO, 1.0)
	assert_true(character.is_crouching)
	assert_almost_eq((collider.shape as CapsuleShape3D).height, 0.6, GConst.ERROR_INTERVAL)
	
	character.input_on = false
	character.simulate_movement(0.5, Vector3.ZERO, 1.0)
	assert_false(character.is_crouching, "input_on = false stops holding crouch.")
	character.input_on = true
	
	character.simulation_mode = ShortCharacter3D.SimulationMode.MANUAL
	character.simulate_movement(0.5, Vector3.ZERO, 1.0)
	assert_false(character.is_crouching, "MANUAL mode does not auto-simulate crouch inside simulate_movement.")
	
	character.crouch_action = &"nonexistent_crouch"
	assert_false(character.get_wants_crouch())
	character.crouch_action = &"walk_down"

func test_step_up() -> void:
	character.simulation_mode = ShortCharacter3D.SimulationMode.MANUAL
	character.motion_mode = CharacterBody3D.MOTION_MODE_GROUNDED
	character.move_on = true
	character.gravity_on = true
	character.step_on = true
	character.step_max_height = 0.3
	character.step_probe_distance = 0.25
	_add_capsule_shape(character)
	_add_floor()
	
	# Front face at z = -0.5 so capsule (radius 0.3 at z = 0) approaches cleanly before contact.
	var step := _add_floor(Vector3(0.0, 0.1, -1.5), Vector3(2.0, 0.2, 2.0))
	await wait_physics_frames(2)
	
	character.simulate_movement(1.0 / 60.0, Vector3.ZERO, 1.0)
	assert_true(character.is_on_floor())
	
	for _i: int in 15:
		character.simulate_movement(1.0 / 60.0, Vector3.FORWARD, 1.0)
	assert_gte(character.position.y, 0.19)
	assert_lt(character.position.z, -0.35)
	
	step.position = Vector3(50.0, 0.1, -1.5)
	_add_floor(Vector3(0.0, 0.3, -1.5), Vector3(2.0, 0.6, 2.0))
	character.position = Vector3.ZERO
	character.velocity = Vector3.ZERO
	await wait_physics_frames(2)
	character.simulate_movement(1.0 / 60.0, Vector3.ZERO, 1.0)
	for _i: int in 15:
		character.simulate_movement(1.0 / 60.0, Vector3.FORWARD, 1.0)
	assert_lt(character.position.y, 0.05)
	
	# Reset with 0.2m step back in place, verify step_on = false and low ceiling block step-up.
	step.position = Vector3(0.0, 0.1, -1.5)
	character.step_on = false
	character.position = Vector3.ZERO
	character.velocity = Vector3.ZERO
	await wait_physics_frames(2)
	character.simulate_movement(1.0 / 60.0, Vector3.ZERO, 1.0)
	for _i: int in 15:
		character.simulate_movement(1.0 / 60.0, Vector3.FORWARD, 1.0)
	assert_lt(character.position.y, 0.05, "step_on = false must not step up.")
	
	# Ceiling bottom at y = 1.95 leaves only 0.15m headroom for a 1.8m capsule (< 0.2m step height).
	character.step_on = true
	_add_floor(Vector3(0.0, 2.45, -1.5), Vector3(4.0, 1.0, 4.0))
	character.position = Vector3.ZERO
	character.velocity = Vector3.ZERO
	await wait_physics_frames(2)
	character.simulate_movement(1.0 / 60.0, Vector3.ZERO, 1.0)
	for _i: int in 15:
		character.simulate_movement(1.0 / 60.0, Vector3.FORWARD, 1.0)
	assert_lt(character.position.y, 0.05, "Low ceiling must prevent stepping onto 0.2m step.")

func test_configuration_warnings() -> void:
	assert_eq(character._get_configuration_warnings(), PackedStringArray([]))
	
	character.move_on = true
	character.motion_mode = CharacterBody3D.MOTION_MODE_FLOATING
	assert_gt(character._get_configuration_warnings().size(), 0)
	
	character.move_left = &"walk_left"
	character.move_up = &"walk_up"
	assert_eq(character._get_configuration_warnings(), PackedStringArray([]))
	
	character.motion_mode = CharacterBody3D.MOTION_MODE_GROUNDED
	assert_gt(character._get_configuration_warnings().size(), 0)
	character.move_up = &""
	character.move_down = &"walk_down"
	assert_gt(character._get_configuration_warnings().size(), 0)
	character.move_down = &""
	assert_eq(character._get_configuration_warnings(), PackedStringArray([]))
	
	character.move_speed_on = true
	assert_gt(character._get_configuration_warnings().size(), 0)
	character.move_speed_on = false
	
	character.gravity_on = true
	character.motion_mode = CharacterBody3D.MOTION_MODE_FLOATING
	assert_gt(character._get_configuration_warnings().size(), 0)
	
	character.motion_mode = CharacterBody3D.MOTION_MODE_GROUNDED
	character.jump_on = true
	assert_gt(character._get_configuration_warnings().size(), 0)
	character.jump_action = &"walk_up"
	assert_eq(character._get_configuration_warnings(), PackedStringArray([]))
	
	character.gravity_multiplier = 0.0
	assert_gt(character._get_configuration_warnings().size(), 0)
	character.jump_strength_mode = ShortCharacter3D.JumpStrengthMode.VELOCITY
	assert_eq(character._get_configuration_warnings(), PackedStringArray([]))
	
	character.jump_on = false
	character.gravity_on = false
	character.move_on = false
	
	character.crouch_on = true
	assert_gt(character._get_configuration_warnings().size(), 0)
	character.crouch_action = &"walk_down"
	var bad_collider := CollisionShape3D.new()
	bad_collider.shape = BoxShape3D.new()
	character.add_child(bad_collider)
	character.crouch_collision_shape = bad_collider
	assert_gt(character._get_configuration_warnings().size(), 0)
	bad_collider.shape = CapsuleShape3D.new()
	assert_eq(character._get_configuration_warnings(), PackedStringArray([]))
	character.crouch_on = false
	
	character.bob_on = true
	assert_gt(character._get_configuration_warnings().size(), 0)
	var anim_player := AnimationPlayer.new()
	character.add_child(anim_player)
	character.bob_animation_player = anim_player
	assert_eq(character._get_configuration_warnings(), PackedStringArray([]))
	character.bob_on = false
	
	character.look_on = true
	assert_gt(character._get_configuration_warnings().size(), 0)
	var pivot := Node3D.new()
	character.add_child(pivot)
	character.look_pivot = pivot
	assert_eq(character._get_configuration_warnings(), PackedStringArray([]))
#endregion tests


#region classes
class CustomJumpCharacter3D extends ShortCharacter3D:
	var allow_jump: bool = true
	var did_custom_logic: bool = false
	
	
	func can_jump() -> bool:
		return allow_jump
	
	func _jump_logic() -> void:
		did_custom_logic = true
#endregion classes
