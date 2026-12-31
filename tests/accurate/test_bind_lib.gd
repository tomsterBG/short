extends GutTest


#region tests
func test_bind():
	var fold_button := FoldButton.new()
	var control := Control.new()
	add_child_autofree(fold_button)
	add_child_autofree(control)
	
	var context := BindLib.BindContext.new(fold_button, &"button_pressed", control, &"visible", &"pressed")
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
	
	for connection in fold_button.pressed.get_connections():
		fold_button.pressed.disconnect(connection.callable)
	
	fold_button.toggle()
	fold_button.pressed.emit()
	assert_false(fold_button.button_pressed)
	assert_true(control.visible)
	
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
