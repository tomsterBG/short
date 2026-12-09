extends GutTest


#region variables
var player: ButtonAudioPlayer
#endregion variables


#region virtual
func before_each():
	player = ButtonAudioPlayer.new()
	add_child_autofree(player)
#endregion virtual


#region tests
func test_initial_values():
	assert_null(player.button)
	assert_null(player.press_stream)
	assert_null(player.toggle_off_stream)
	assert_null(player.hover_stream)
	assert_eq(player.press_stream_from_position, 0.0)

func test_initial_method_values():
	assert_eq(player._get_configuration_warnings().size(), 1)

func test_set_button():
	var button_1 := Button.new()
	var button_2 := Button.new()
	add_child_autofree(button_1)
	add_child_autofree(button_2)
	
	player.button = button_1
	assert_true(button_1.pressed.is_connected(player._on_button_pressed))
	assert_true(button_1.mouse_entered.is_connected(player._on_button_mouse_entered))
	assert_eq(player._get_configuration_warnings().size(), 0)
	
	player.button = button_2
	assert_false(button_1.pressed.is_connected(player._on_button_pressed), "Old button signal disconnected.")
	assert_false(button_1.mouse_entered.is_connected(player._on_button_mouse_entered), "Old button hover signal disconnected.")
	assert_true(button_2.pressed.is_connected(player._on_button_pressed), "New button signal connected.")
	assert_true(button_2.mouse_entered.is_connected(player._on_button_mouse_entered), "New button hover signal connected.")
	
	player.button = null
	assert_false(button_2.pressed.is_connected(player._on_button_pressed))
	assert_false(button_2.mouse_entered.is_connected(player._on_button_mouse_entered))
	assert_eq(player._get_configuration_warnings().size(), 1)

func test__on_button_pressed():
	var button := Button.new()
	add_child_autofree(button)
	player.button = button
	
	var press_stream := AudioStreamWAV.new()
	var off_stream := AudioStreamWAV.new()
	player.press_stream = press_stream
	player._on_button_pressed()
	assert_eq(player.stream, press_stream)
	
	button.toggle_mode = true
	button.button_pressed = true
	player.toggle_off_stream = off_stream
	player._on_button_pressed()
	assert_eq(player.stream, press_stream, "Toggling on uses press_stream.")
	
	button.button_pressed = false
	player._on_button_pressed()
	assert_eq(player.stream, off_stream, "Toggling off uses toggle_off_stream.")

func test__on_button_mouse_entered():
	var hover_stream := AudioStreamWAV.new()
	player._on_button_mouse_entered()
	assert_null(player.stream, "Null hover_stream does nothing.")
	
	player.hover_stream = hover_stream
	player._on_button_mouse_entered()
	assert_eq(player.stream, hover_stream)
#endregion tests
