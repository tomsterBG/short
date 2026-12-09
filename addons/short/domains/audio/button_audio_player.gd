# IDEAS:
# - Differentiate between press and toggle on/toggle off.
# - Add hover sound.

## An [AudioStreamPlayer] that specifically plays sounds for any [BaseButton].
##[br][br][b]Note:[/b] This assumes that the [SignalLib] class exists.

@tool
class_name ButtonAudioPlayer extends AudioStreamPlayer


#region variables
## The button to play audio for.
@export var button: BaseButton: set = set_button

## Played when [member button] is pressed.
@export var press_stream: AudioStream

## The position to begin playing [member press_stream] at.
@export var press_stream_from_position: float = 0.0
#endregion variables


#region setters
func set_button(value: BaseButton) -> void:
	SignalLib.reconnect(button, value, &"pressed", _on_button_pressed)
	button = value
	if Engine.is_editor_hint():
		update_configuration_warnings()
#endregion setters


#region virtual
## Runs when [member button] is pressed.
func _on_button_pressed() -> void:
	stream = press_stream
	play(press_stream_from_position)

func _get_configuration_warnings() -> PackedStringArray:
	var result: PackedStringArray
	if !button:
		result.append("Missing button. This node won't do anything.")
	return result
#endregion virtual
