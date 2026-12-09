extends GutTest


#region variables
var slider: ShortVSlider
#endregion variables


#region virtual
func before_each():
	slider = ShortVSlider.new()
	add_child_autofree(slider)
#endregion virtual


#region tests
func test_initial_values():
	assert_false(slider.bind_properties_enabled, "Bind properties is disabled.")
	assert_true(slider.bind_properties_array.is_empty(), "Bind properties array is empty.")
	assert_false(slider.tooltip_enabled, "Tooltip is disabled.")
	assert_false(slider.tooltip_format_string.is_empty(), "Tooltip format string isn't empty.")
	assert_eq(slider.tooltip_properties, "min_value,value,max_value")

func test__get_tooltip():
	assert_eq(slider._get_tooltip(Vector2.ZERO), slider.tooltip_text, "Disabled by default.")
	slider.tooltip_enabled = true
	slider.value = 50.0
	assert_eq(slider._get_tooltip(Vector2.ZERO), "min: 0, current: 50, max: 100")

func test__value_changed():
	var control := Control.new()
	add_child_autofree(control)
	var binding := PropertyBinding.new()
	binding.node_a = slider
	binding.node_b = control
	binding.path_a = ^":value"
	binding.path_b = ^":position:y"
	
	slider.value = 42.0
	slider.bind_properties_enabled = true
	slider.bind_properties_array = [binding]
	slider._value_changed(42.0)
	assert_eq(control.position.y, 42.0)
#endregion tests
