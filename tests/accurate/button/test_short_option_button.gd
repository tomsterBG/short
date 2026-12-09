extends GutTest


#region variables
var button: ShortOptionButton
#endregion variables


#region virtual
func before_each():
	button = ShortOptionButton.new()
	add_child_autofree(button)
#endregion virtual


#region tests
func test_initial_values():
	assert_false(button.bind_properties_enabled, "Bind properties is disabled.")
	assert_true(button.bind_properties_array.is_empty(), "Bind properties array is empty.")
	assert_false(button.tooltip_enabled, "Tooltip is disabled.")
	assert_false(button.tooltip_format_string.is_empty(), "Tooltip format string isn't empty.")
	assert_eq(button.tooltip_properties, "selected", "Tooltip properties defaults to selected.")

func test__get_tooltip():
	assert_eq(button._get_tooltip(Vector2.ZERO), button.tooltip_text, "Disabled by default.")
	button.add_item("A")
	button.add_item("B")
	button.select(1)
	button.tooltip_enabled = true
	assert_eq(button._get_tooltip(Vector2.ZERO), "selected: 1")

func test__on_item_selected():
	var label := Label.new()
	add_child_autofree(label)
	var binding := PropertyBinding.new()
	binding.node_a = button
	binding.node_b = label
	binding.path_a = ^":text"
	binding.path_b = ^":text"
	
	button.add_item("A")
	button.add_item("B")
	button.select(1)
	button.bind_properties_enabled = true
	button.bind_properties_array = [binding]
	button._on_item_selected(1)
	assert_eq(label.text, "B")
#endregion tests
