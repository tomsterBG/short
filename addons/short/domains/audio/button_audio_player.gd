## An [AudioStreamPlayer] that specifically plays sounds for any [BaseButton].
##[br][br][note]This assumes that the [SignalLib] class exists.[/note]

@tool
class_name ButtonAudioPlayer extends AudioStreamPlayer


#region variables
## The button to play audio for.
@export var button: BaseButton: set = set_button

@export_group("Press", "press_")

## Played when [member button] is pressed.
@export var press_stream: AudioStream

## The position to begin playing [member press_stream] at.
@export_custom(PROPERTY_HINT_NONE, "suffix:sec") var press_stream_from_position: float = 0.0: set = set_press_stream_from_position

@export_group("Toggle Off", "toggle_off_")

## Optional stream played when a toggleable [member button] is toggled off. Falls back to [member press_stream] (and [member press_stream_from_position]) when [code]null[/code].
@export var toggle_off_stream: AudioStream

## The position to begin playing [member toggle_off_stream] at.
@export_custom(PROPERTY_HINT_NONE, "suffix:sec") var toggle_off_stream_from_position: float = 0.0: set = set_toggle_off_stream_from_position

@export_group("Hover", "hover_")

## Optional stream played when the mouse hovers over [member button].
@export var hover_stream: AudioStream

## The position to begin playing [member hover_stream] at.
@export_custom(PROPERTY_HINT_NONE, "suffix:sec") var hover_stream_from_position: float = 0.0: set = set_hover_stream_from_position
#endregion variables


#region setters
func set_button(value: BaseButton) -> void:
	SignalLib.reconnect(button, value, &"pressed", _on_button_pressed)
	SignalLib.reconnect(button, value, &"mouse_entered", _on_button_mouse_entered)
	button = value
	if Engine.is_editor_hint():
		update_configuration_warnings()

func set_press_stream_from_position(value: float) -> void:
	press_stream_from_position = maxf(value, 0.0)

func set_toggle_off_stream_from_position(value: float) -> void:
	toggle_off_stream_from_position = maxf(value, 0.0)

func set_hover_stream_from_position(value: float) -> void:
	hover_stream_from_position = maxf(value, 0.0)
#endregion setters


#region virtual
## Runs when [member button] is pressed.
func _on_button_pressed() -> void:
	if Engine.is_editor_hint(): return
	var target_stream: AudioStream = press_stream
	var from_pos: float = press_stream_from_position
	if button and button.toggle_mode and !button.button_pressed and toggle_off_stream:
		target_stream = toggle_off_stream
		from_pos = toggle_off_stream_from_position
	if !target_stream: return
	stream = target_stream
	play(from_pos)

## Runs when the mouse enters [member button].
func _on_button_mouse_entered() -> void:
	if Engine.is_editor_hint() or !hover_stream: return
	stream = hover_stream
	play(hover_stream_from_position)

func _get_configuration_warnings() -> PackedStringArray:
	var result: PackedStringArray = []
	if !button:
		result.append("Missing button. This node won't do anything.")
	return result
#endregion virtual
