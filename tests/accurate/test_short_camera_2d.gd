extends GutTest


#region variables
var camera: ShortCamera2D
#endregion variables


#region virtual
func before_each():
	camera = ShortCamera2D.new()
	add_child_autofree(camera)
#endregion virtual


#region tests
func test_initial_values():
	assert_false(camera.move_on)
	assert_eq(camera.move_speed, 600.0)
	assert_true(camera.move_in_view_space)
	assert_false(camera.pan_on)
	assert_false(camera.pan_limit_on)
	assert_eq(camera.pan_limit_rect, Rect2())
	assert_false(camera.zoom_on)
	assert_eq(camera.zoom_factor, 1.2)
	assert_true(camera.zoom_to_mouse)
	assert_eq(camera.zoom_offset, Vector2.ZERO)
	assert_false(camera.rotate_on)
	assert_true(camera.shake_enabled)
	assert_false(camera.is_shaking())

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
	camera.shake_enabled = false
	assert_false(camera.is_shaking())
	assert_almost_eq(camera.offset.x, 50.0, GConst.ERROR_INTERVAL)
	assert_almost_eq(camera.offset.y, -20.0, GConst.ERROR_INTERVAL)
#endregion tests
