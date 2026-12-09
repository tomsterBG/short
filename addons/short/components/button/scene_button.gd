# TODO:
# IDEAS:
# - Hide scene(_path) in the inspector when reload_current is true.

## A button that changes the current scene.
##
## When the button is pressed, the [member scene] will be loaded.
##[br][br][b]Note:[/b] This overrides [method Node._enter_tree], [method Node._exit_tree], [method Node._get_configuration_warnings], [method Object._validate_property], and [method BaseButton._pressed]. Use [code]super()[/code] if you want to extend the same methods.
##[br][br][b]Note:[/b] This assumes that the [AudioLib] and [SignalLib] classes exist.

@tool
class_name SceneButton extends Button


#region variables
## Changes to this [PackedScene] when the button is pressed.
@export var scene: PackedScene: set = set_scene

## Loads and changes to this scene when the button is pressed. Useful when [member scene] causes circular dependency.
@export_file("*.tscn") var scene_path: String: set = set_scene_path

## If [code]true[/code], sets [member SceneTree.paused] to [code]false[/code] before changing the scene.
@export var unpause_on_change: bool = true

## If [code]true[/code], reloads the current scene instead of switching to [member scene] or [member scene_path].
@export var reload_current: bool = false: set = set_reload_current

@export_group("Audio")

## [AudioStream] to play when the button is pressed.
@export var press_stream: AudioStream: set = set_press_stream

## The volume to play [member press_stream] at.
@export var press_stream_volume_db: float = 0.0

## The position to begin playing [member press_stream] at.
@export_custom(PROPERTY_HINT_NONE, "suffix:sec") var press_stream_from_position: float = 0.0: set = set_press_stream_from_position

## Target audio bus for [member press_stream].
@export var press_stream_bus: StringName = &"Master": set = set_press_stream_bus
#endregion variables


#region setters
func set_scene(value: PackedScene) -> void:
	scene = value
	if Engine.is_editor_hint(): update_configuration_warnings()

func set_scene_path(value: String) -> void:
	scene_path = value
	if Engine.is_editor_hint(): update_configuration_warnings()

func set_reload_current(value: bool) -> void:
	reload_current = value
	if Engine.is_editor_hint(): update_configuration_warnings()

func set_press_stream(value: AudioStream) -> void:
	press_stream = value
	if Engine.is_editor_hint(): update_configuration_warnings()

func set_press_stream_from_position(value: float) -> void:
	press_stream_from_position = maxf(value, 0.0)

func set_press_stream_bus(value: StringName) -> void:
	press_stream_bus = value
	if Engine.is_editor_hint(): update_configuration_warnings()
#endregion setters


#region methods
## Changes to [member scene] or [member scene_path], or reloads the current scene if [member reload_current] is [code]true[/code].
func change_scene() -> void:
	if unpause_on_change:
		get_tree().paused = false
	if reload_current:
		get_tree().reload_current_scene()
	elif scene:
		get_tree().change_scene_to_packed(scene)
	else:
		get_tree().change_scene_to_file(scene_path)
#endregion methods


#region virtual
func _enter_tree() -> void:
	if !Engine.is_editor_hint(): return
	SignalLib.safe_connect(AudioServer, &"bus_layout_changed", _on_audio_bus_changed)
	SignalLib.safe_connect(AudioServer, &"bus_renamed", _on_audio_bus_renamed)

func _exit_tree() -> void:
	if !Engine.is_editor_hint(): return
	SignalLib.safe_disconnect(AudioServer, &"bus_layout_changed", _on_audio_bus_changed)
	SignalLib.safe_disconnect(AudioServer, &"bus_renamed", _on_audio_bus_renamed)

func _validate_property(property: Dictionary) -> void:
	if property.name == &"press_stream_bus":
		property.hint = PROPERTY_HINT_ENUM
		property.hint_string = AudioLib.get_bus_names()

func _pressed() -> void:
	if press_stream:
		AudioLib.play_persistent(AudioLib.PlayContext.new(press_stream, press_stream_volume_db, press_stream_from_position, press_stream_bus))
	change_scene()

func _get_configuration_warnings() -> PackedStringArray:
	var warnings: PackedStringArray = []
	if !reload_current and !scene and !scene_path:
		warnings.append("Missing scene. The button won't do anything.")
	if press_stream and AudioServer.get_bus_index(press_stream_bus) == -1:
		warnings.append("Audio bus '%s' does not exist." % press_stream_bus)
	return warnings
#endregion virtual


#region internal
func _on_audio_bus_changed() -> void:
	notify_property_list_changed()
	update_configuration_warnings()

func _on_audio_bus_renamed(_bus_index: int, _old_name: StringName, _new_name: StringName) -> void:
	notify_property_list_changed()
	update_configuration_warnings()
#endregion internal
