extends GutTest


#region variables
var fold_button: FoldButton
var control: Control
var context: BindLib.BindContext
#endregion variables


#region virtual
func before_each() -> void:
	fold_button = FoldButton.new()
	control = Control.new()
	add_child_autofree(fold_button)
	add_child_autofree(control)
	context = BindLib.BindContext.new(fold_button, &"button_pressed", control, &"visible", &"pressed")
#endregion virtual


#region tests
func test_bind_source_property() -> void:
	assert_false(fold_button.button_pressed)
	assert_true(control.visible)
	
	BindLib.bind(context)
	assert_false(fold_button.button_pressed)
	assert_false(control.visible)
	
	fold_button.toggle()
	assert_true(fold_button.button_pressed)
	assert_false(control.visible)
	
	fold_button.pressed.emit()
	assert_true(fold_button.button_pressed)
	assert_true(control.visible)

func test_bind_signal_arg_1_is_value() -> void:
	context.source_signal = &"toggled"
	context.bind_mode = BindLib.BindContext.BindMode.SIGNAL_ARG_1_IS_VALUE
	BindLib.bind(context)
	assert_false(fold_button.button_pressed)
	assert_false(control.visible)
	
	fold_button.toggle()
	assert_true(fold_button.button_pressed)
	assert_true(control.visible)
	
	fold_button.toggle()
	assert_false(fold_button.button_pressed)
	assert_false(control.visible)
#endregion tests
