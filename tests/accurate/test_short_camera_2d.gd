extends GutTest


#region variables
var camera: ShortCamera2D
#endregion variables


#region virtual
func before_each():
	camera = ShortCamera2D.new()
	add_child_autofree(camera)

func after_each():
	Input.action_release(&"walk_left")
	Input.action_release(&"walk_right")
	Input.action_release(&"walk_up")
	Input.action_release(&"walk_down")
#endregion virtual


#region tests
func test_initial_values():
	assert_true(camera.input_on)
	
	assert_false(camera.move_on)
	assert_eq(camera.move_speed, 600.0)
	assert_true(camera.move_in_view_space)
	
	assert_false(camera.pan_on)
	assert_eq(camera.pan_mouse_mask, 2)
	assert_true(camera.pan_in_view_space)
	assert_eq(camera.pan_property, &"position")
	assert_false(camera.pan_limit_on)
	assert_eq(camera.pan_limit_rect, Rect2())
	
	assert_false(camera.zoom_on)
	assert_eq(camera.zoom_factor, 1.2)
	assert_true(camera.zoom_to_mouse)
	assert_eq(camera.zoom_in, &"")
	assert_eq(camera.zoom_out, &"")
	assert_eq(camera.zoom_property, &"zoom")
	assert_eq(camera.zoom_offset, Vector2.ZERO)
	
	assert_false(camera.rotate_on)
	assert_eq(camera.rotate_speed, PI / 2.0)
	assert_eq(camera.rotate_left, &"")
	assert_eq(camera.rotate_right, &"")
	
	assert_true(camera.shake_on)

func test_initial_method_values():
	assert_eq(camera.get_move_direction(), Vector2.ZERO)
	assert_eq(camera.get_move_speed_multi(), 1.0)
	assert_eq(camera.get_rotate_direction(), 0.0)
	assert_false(camera.is_shaking())
	assert_eq(camera._get_configuration_warnings(), PackedStringArray([]))

func test_set_move_speed():
	camera.move_speed = -100.0
	assert_eq(camera.move_speed, 0.0)

func test_do_zoom_in_and_out():
	camera.zoom_to_mouse = false
	camera.do_zoom_in()
	assert_almost_eq(camera.zoom.x, 1.2, GConst.ERROR_INTERVAL)
	assert_almost_eq(camera.zoom.y, 1.2, GConst.ERROR_INTERVAL)
	camera.do_zoom_out()
	assert_almost_eq(camera.zoom.x, 1.0, GConst.ERROR_INTERVAL)
	assert_almost_eq(camera.zoom.y, 1.0, GConst.ERROR_INTERVAL)

func test_zoom_offset():
	camera.zoom_to_mouse = false
	
	camera.zoom_offset = Vector2(0.2, 0.2)
	assert_almost_eq(camera.zoom.x, 1.2, GConst.ERROR_INTERVAL)
	camera.zoom_offset = Vector2(0.05, 0.05)
	assert_almost_eq(camera.zoom.x, 1.05, GConst.ERROR_INTERVAL)
	
	camera.do_zoom_in()
	assert_almost_eq(camera.zoom.x, 1.25, GConst.ERROR_INTERVAL)
	camera.zoom_offset = Vector2.ZERO
	assert_almost_eq(camera.zoom.x, 1.2, GConst.ERROR_INTERVAL)
	
	camera.zoom_limit_on = true
	camera.zoom_min = Vector2(0.5, 0.5)
	camera.zoom_max = Vector2(1.2, 1.2)
	camera.zoom_offset = Vector2(0.3, 0.3)
	camera.do_zoom_in()
	camera.zoom_offset = Vector2.ZERO
	assert_almost_eq(camera.zoom.x, 1.2, GConst.ERROR_INTERVAL)
	
	camera.zoom_property = &"zoom"
	camera.zoom = Vector2.ONE
	camera.zoom_offset = Vector2(0.5, 0.5)
	camera.zoom_property = &"offset"
	camera.offset = Vector2(10.0, 20.0)
	camera.zoom_offset = Vector2(1.0, 2.0)
	assert_almost_eq(camera.offset.x, 11.0, GConst.ERROR_INTERVAL)
	assert_almost_eq(camera.offset.y, 22.0, GConst.ERROR_INTERVAL)

func test_pan_limit():
	camera.pan_on = true
	camera.pan_limit_on = true
	camera.pan_limit_rect = Rect2(-100.0, 0.0, 200.0, 0.0)
	
	camera._apply_pan(Vector2(-500.0, 200.0))
	assert_eq(camera.position, Vector2(100.0, 0.0), "Clamped to right end of rect.")
	camera._apply_pan(Vector2(500.0, -200.0))
	assert_eq(camera.position, Vector2(-100.0, 0.0), "Clamped to left end of rect.")

func test_shake():
	camera.offset = Vector2(50.0, -20.0)
	camera.position = Vector2(75.0, 10.0)
	
	camera.shake(10.0, 0.5)
	assert_true(camera.is_shaking())
	camera.simulate_shake(0.1)
	assert_eq(camera.position, Vector2(75.0, 10.0), "Shake must never alter camera.position.")
	
	camera.shake(1.0, 0.5)
	assert_true(camera.is_shaking())
	
	camera.simulate_shake(0.5)
	assert_false(camera.is_shaking())
	assert_almost_eq(camera.offset.x, 50.0, GConst.ERROR_INTERVAL)
	assert_almost_eq(camera.offset.y, -20.0, GConst.ERROR_INTERVAL)
	
	camera.shake(10.0, 0.5)
	camera.simulate_shake(0.1)
	camera.shake_on = false
	assert_false(camera.is_shaking())
	assert_almost_eq(camera.offset.x, 50.0, GConst.ERROR_INTERVAL)
	assert_almost_eq(camera.offset.y, -20.0, GConst.ERROR_INTERVAL)

func test_get_move_direction():
	camera.move_left = &"walk_left"
	camera.move_right = &"walk_right"
	camera.move_up = &"walk_up"
	camera.move_down = &"walk_down"
	
	Input.action_press(&"walk_left")
	assert_eq(camera.get_move_direction(), Vector2.LEFT)
	Input.action_press(&"walk_up")
	assert_eq(camera.get_move_direction(), (Vector2.LEFT + Vector2.UP).normalized())
	Input.action_press(&"walk_right")
	assert_eq(camera.get_move_direction(), Vector2.UP)
	Input.action_press(&"walk_down")
	assert_eq(camera.get_move_direction(), Vector2.ZERO)
	Input.action_release(&"walk_left")
	Input.action_release(&"walk_right")
	Input.action_release(&"walk_up")
	Input.action_release(&"walk_down")
	
	Input.action_press(&"walk_down", 0.5)
	assert_almost_eq(camera.get_move_direction().y, 0.5, GConst.ERROR_INTERVAL)
	camera.input_on = false
	assert_eq(camera.get_move_direction(), Vector2.ZERO)
	camera.input_on = true
	Input.action_release(&"walk_down")
	
	camera.move_left = &"missing_left"
	camera.move_right = &"missing_right"
	assert_eq(camera.get_move_direction(), Vector2.ZERO)

func test_get_move_speed_multi():
	camera.move_faster = &"walk_up"
	camera.move_slower = &"walk_down"
	
	Input.action_press(&"walk_up")
	assert_eq(camera.get_move_speed_multi(), 1.0)
	camera.move_speed_on = true
	assert_eq(camera.get_move_speed_multi(), 2.0)
	Input.action_press(&"walk_down")
	assert_almost_eq(camera.get_move_speed_multi(), 1.0, GConst.ERROR_INTERVAL)
	Input.action_release(&"walk_up")
	assert_eq(camera.get_move_speed_multi(), 0.5)
	camera.input_on = false
	assert_eq(camera.get_move_speed_multi(), 1.0)
	camera.input_on = true
	Input.action_release(&"walk_down")
	
	camera.move_faster = &"missing_fast"
	camera.move_slower = &"missing_slow"
	assert_eq(camera.get_move_speed_multi(), 1.0)

func test_get_rotate_direction():
	camera.rotate_left = &"walk_left"
	camera.rotate_right = &"walk_right"
	
	Input.action_press(&"walk_left")
	assert_eq(camera.get_rotate_direction(), -1.0)
	Input.action_press(&"walk_right")
	assert_eq(camera.get_rotate_direction(), 0.0)
	Input.action_release(&"walk_left")
	assert_eq(camera.get_rotate_direction(), 1.0)
	camera.input_on = false
	assert_eq(camera.get_rotate_direction(), 0.0)
	camera.input_on = true
	Input.action_release(&"walk_right")
	
	camera.rotate_left = &"missing_left"
	camera.rotate_right = &"missing_right"
	assert_eq(camera.get_rotate_direction(), 0.0)

func test_input_on_gates_unhandled_input():
	camera.input_on = false
	camera.zoom_on = true
	camera.zoom_to_mouse = false
	camera.zoom_in = &"walk_up"
	
	var event := InputEventAction.new()
	event.action = &"walk_up"
	event.pressed = true
	camera._unhandled_input(event)
	assert_eq(camera.zoom, Vector2.ONE)
	
	camera.input_on = true
	camera.zoom_in = &"missing_zoom"
	camera._unhandled_input(event)
	assert_eq(camera.zoom, Vector2.ONE)

func test_configuration_warnings() -> void:
	camera.move_on = true
	assert_gt(camera._get_configuration_warnings().size(), 0)
	camera.move_left = &"walk_left"
	assert_eq(camera._get_configuration_warnings(), PackedStringArray([]))
	
	camera.move_speed_on = true
	assert_gt(camera._get_configuration_warnings().size(), 0)
	camera.move_speed_on = false
	camera.move_on = false
	camera.move_left = &""
	
	camera.pan_on = true
	camera.pan_mouse_mask = 0
	assert_gt(camera._get_configuration_warnings().size(), 0)
	camera.pan_mouse_mask = MOUSE_BUTTON_MASK_RIGHT
	camera.pan_property = &"non_existent"
	assert_gt(camera._get_configuration_warnings().size(), 0)
	camera.pan_property = &"position"
	camera.pan_limit_on = true
	camera.pan_limit_rect = Rect2(0, 0, -10, 10)
	assert_gt(camera._get_configuration_warnings().size(), 0)
	camera.pan_on = false
	camera.pan_limit_on = false
	
	camera.zoom_on = true
	assert_gt(camera._get_configuration_warnings().size(), 0)
	camera.zoom_in = &"walk_up"
	assert_eq(camera._get_configuration_warnings(), PackedStringArray([]))
	camera.zoom_limit_on = true
	camera.zoom_min = Vector2(2.0, 2.0)
	camera.zoom_max = Vector2(1.0, 1.0)
	assert_gt(camera._get_configuration_warnings().size(), 0)
	camera.zoom_on = false
	camera.zoom_limit_on = false
	camera.zoom_in = &""
	
	camera.ignore_rotation = false
	camera.rotate_on = true
	assert_gt(camera._get_configuration_warnings().size(), 0)
	camera.rotate_left = &"walk_left"
	assert_eq(camera._get_configuration_warnings(), PackedStringArray([]))
	camera.ignore_rotation = true
	assert_gt(camera._get_configuration_warnings().size(), 0)
#endregion tests
