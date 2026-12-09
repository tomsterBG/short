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
	assert_false(camera.zoom_on)
	assert_eq(camera.zoom_factor, 1.2)
	assert_true(camera.zoom_to_mouse)
	assert_false(camera.rotate_on)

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
#endregion tests
