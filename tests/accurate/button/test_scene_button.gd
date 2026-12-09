extends GutTest


#region variables
var scene_button: SceneButton
#endregion variables


#region virtual
func before_each():
	scene_button = SceneButton.new()
	add_child_autofree(scene_button)
	watch_signals(scene_button)

func after_each():
	get_tree().paused = false
#endregion virtual


#region tests
func test_initial_values():
	assert_null(scene_button.scene, "Scene is null.")
	assert_true(scene_button.scene_path.is_empty(), "Scene path is empty.")
	assert_true(scene_button.unpause_on_change, "Unpause on change is enabled.")
	assert_false(scene_button.reload_current, "Reload current is disabled.")
	assert_null(scene_button.press_stream, "Press stream is null.")
	assert_eq(scene_button.press_stream_from_position, 0.0)
	assert_eq(scene_button.press_stream_volume_db, 0.0)
	assert_eq(scene_button.press_stream_bus, &"Master")

func test_initial_method_values():
	assert_eq(scene_button._get_configuration_warnings().size(), 1, "Scene is null.")

func test_set_reload_current():
	scene_button.reload_current = true
	assert_eq(scene_button._get_configuration_warnings().size(), 0, "Reload current needs no scene.")
#endregion tests
