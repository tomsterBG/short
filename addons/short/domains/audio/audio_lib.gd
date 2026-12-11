## @experimental: This class could change.
## Work with audio.
##
## Available in all scripts without any setup.

@abstract class_name AudioLib extends Object


#region constants
## A scene containing an untouched [AudioStreamPlayer].
##[br][br][note]Useful for [member AudioLib.PlayContext.scene] default.[/note]
const AUDIO_STREAM_PLAYER_SCENE: PackedScene = preload("uid://ba8ngs2g857pm")
#endregion constants


#region setters
## Sets the linear volume of audio bus [param bus_name] (clamped [code]>= 0.0[/code]). Asserts that the bus exists.
static func set_bus_volume_linear(bus_name: StringName, volume_linear: float) -> void:
	var bus_index: int = AudioServer.get_bus_index(bus_name)
	assert(bus_index != -1, "Audio bus '%s' does not exist." % bus_name)
	AudioServer.set_bus_volume_linear(bus_index, maxf(volume_linear, 0.0))

## Sets the mute state of audio bus [param bus_name]. Asserts that the bus exists.
static func set_bus_mute(bus_name: StringName, muted: bool) -> void:
	var bus_index: int = AudioServer.get_bus_index(bus_name)
	assert(bus_index != -1, "Audio bus '%s' does not exist." % bus_name)
	AudioServer.set_bus_mute(bus_index, muted)
#endregion setters


#region getters
## Returns the linear volume of audio bus [param bus_name]. Asserts that the bus exists.
static func get_bus_volume_linear(bus_name: StringName) -> float:
	var bus_index: int = AudioServer.get_bus_index(bus_name)
	assert(bus_index != -1, "Audio bus '%s' does not exist." % bus_name)
	return AudioServer.get_bus_volume_linear(bus_index)

## Returns the peak linear volume of audio bus [param bus_name] on [param channel] (max of left and right channels). Asserts that the bus exists.
static func get_bus_peak_volume_linear(bus_name: StringName, channel: int = 0) -> float:
	var bus_index: int = AudioServer.get_bus_index(bus_name)
	assert(bus_index != -1, "Audio bus '%s' does not exist." % bus_name)
	return db_to_linear(maxf(
		AudioServer.get_bus_peak_volume_left_db(bus_index, channel),
		AudioServer.get_bus_peak_volume_right_db(bus_index, channel)))

## Returns a CSV list of all audio bus names in [AudioServer], suitable for [constant PROPERTY_HINT_ENUM] inside [method Object._validate_property].
static func get_bus_names() -> String:
	var names: PackedStringArray = []
	for i: int in AudioServer.bus_count:
		names.append(AudioServer.get_bus_name(i))
	return ",".join(names)
#endregion getters


#region methods
## Returns [code]true[/code] if audio bus [param bus_name] is muted. Asserts that the bus exists.
static func is_bus_mute(bus_name: StringName) -> bool:
	var bus_index: int = AudioServer.get_bus_index(bus_name)
	assert(bus_index != -1, "Audio bus '%s' does not exist." % bus_name)
	return AudioServer.is_bus_mute(bus_index)

## Plays a stream as a child of [param parent], freeing the player once finished. See [AudioLib.PlayContext].
static func play(parent: Node, context: PlayContext) -> void:
	assert(parent, "Missing parent.")
	assert(context and context.stream and context.scene, "Missing stream or scene.")
	var player: AudioStreamPlayer = context.scene.instantiate()
	player.stream = context.stream
	player.bus = context.bus
	player.volume_db = context.volume_db
	parent.add_child(player)
	player.finished.connect(player.queue_free)
	player.play(context.from_position)

## Plays a stream that persists through scene changes by attaching to [member SceneTree.root]. See [AudioLib.PlayContext].
##[br][br][note]Useful for sounds triggered right before the scene will change.[/note]
static func play_persistent(context: PlayContext) -> void:
	play((Engine.get_main_loop() as SceneTree).root, context)
#endregion methods


#region classes
## Context for [method AudioLib.play] and [method AudioLib.play_persistent].
class PlayContext:
	## [AudioStream] to play.
	var stream: AudioStream
	## Playback volume in decibels.
	var volume_db: float = 0.0
	## Starting playback position in seconds.
	var from_position: float = 0.0
	## Target audio bus name.
	var bus: StringName = &"Master"
	## Scene containing an [AudioStreamPlayer] to instantiate.
	var scene: PackedScene = AUDIO_STREAM_PLAYER_SCENE
	
	
	func _init(p_stream: AudioStream, p_volume_db: float = 0.0, p_from_position: float = 0.0, p_bus: StringName = &"Master", p_scene: PackedScene = AUDIO_STREAM_PLAYER_SCENE) -> void:
		stream = p_stream
		volume_db = p_volume_db
		from_position = p_from_position
		bus = p_bus
		scene = p_scene
#endregion classes
