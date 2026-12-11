## @experimental: This class could change.
## Work with audio.
##
## Available in all scripts without any setup.

@abstract class_name AudioLib extends Object


#region setters
## Sets the decibel volume of audio bus [param bus_name].
static func set_bus_volume_db(bus_name: StringName, volume_db: float) -> void:
	assert(has_bus(bus_name), "Audio bus '%s' does not exist." % bus_name)
	AudioServer.set_bus_volume_db(AudioServer.get_bus_index(bus_name), volume_db)

## Sets the linear volume of audio bus [param bus_name] (clamped [code]>= 0.0[/code]).
static func set_bus_volume_linear(bus_name: StringName, volume_linear: float) -> void:
	assert(has_bus(bus_name), "Audio bus '%s' does not exist." % bus_name)
	AudioServer.set_bus_volume_linear(AudioServer.get_bus_index(bus_name), maxf(volume_linear, 0.0))

## Sets the mute state of audio bus [param bus_name].
static func set_bus_mute(bus_name: StringName, muted: bool) -> void:
	assert(has_bus(bus_name), "Audio bus '%s' does not exist." % bus_name)
	AudioServer.set_bus_mute(AudioServer.get_bus_index(bus_name), muted)
#endregion setters


#region getters
## Returns the linear volume of audio bus [param bus_name].
static func get_bus_volume_linear(bus_name: StringName) -> float:
	assert(has_bus(bus_name), "Audio bus '%s' does not exist." % bus_name)
	return AudioServer.get_bus_volume_linear(AudioServer.get_bus_index(bus_name))

## Returns the peak decibel volume of audio bus [param bus_name] on [param channel] (max of left and right channels).
static func get_bus_peak_volume_db(bus_name: StringName, channel: int = 0) -> float:
	var bus_index: int = AudioServer.get_bus_index(bus_name)
	assert(has_bus(bus_name), "Audio bus '%s' does not exist." % bus_name)
	return maxf(
		AudioServer.get_bus_peak_volume_left_db(bus_index, channel),
		AudioServer.get_bus_peak_volume_right_db(bus_index, channel))

## Returns the peak linear volume of audio bus [param bus_name] on [param channel] (max of left and right channels).
static func get_bus_peak_volume_linear(bus_name: StringName, channel: int = 0) -> float:
	return db_to_linear(get_bus_peak_volume_db(bus_name, channel))

## Returns a CSV list of all audio bus names in [AudioServer], suitable for [constant PROPERTY_HINT_ENUM] inside [method Object._validate_property].
static func get_bus_names() -> String:
	var names: PackedStringArray = []
	for i: int in AudioServer.bus_count:
		names.append(AudioServer.get_bus_name(i))
	return ",".join(names)
#endregion getters


#region methods
## Returns [code]true[/code] if [param bus_name] exists.
static func has_bus(bus_name: StringName) -> bool:
	return AudioServer.get_bus_index(bus_name) != -1

## Returns [code]true[/code] if [param bus_name] is muted.
static func is_bus_mute(bus_name: StringName) -> bool:
	assert(has_bus(bus_name), "Audio bus '%s' does not exist." % bus_name)
	return AudioServer.is_bus_mute(AudioServer.get_bus_index(bus_name))

## Plays a stream as a child of [member AudioLib.PlayContext.parent], freeing the player once finished. See [AudioLib.PlayContext].
static func play(context: PlayContext) -> void:
	var player: AudioStreamPlayer = context.get_stream_player()
	player.finished.connect(player.queue_free)
	player.play(context.from_position)

## Plays a stream that persists through scene changes by attaching to [member SceneTree.root]. See [AudioLib.PlayContext].
##[br][br][note]Useful for sounds triggered right before the scene will change.[/note]
static func play_persistent(context: PlayContext) -> void:
	context.parent = (Engine.get_main_loop() as SceneTree).root
	play(context)

## Plays a stream as a child of [member AudioLib.PlayContext.parent], freeing the player once finished. See [AudioLib.PlayContext].
static func play_2d(context: PlayContext) -> void:
	var player: AudioStreamPlayer2D = context.get_stream_player_2d()
	player.finished.connect(player.queue_free)
	player.play(context.from_position)

## Plays a stream that persists through scene changes by attaching to [member SceneTree.root]. See [AudioLib.PlayContext].
##[br][br][note]Useful for sounds triggered right before the scene will change.[/note]
static func play_persistent_2d(context: PlayContext) -> void:
	context.parent = (Engine.get_main_loop() as SceneTree).root
	play_2d(context)

## Plays a stream as a child of [member AudioLib.PlayContext.parent], freeing the player once finished. See [AudioLib.PlayContext].
static func play_3d(context: PlayContext) -> void:
	var player: AudioStreamPlayer3D = context.get_stream_player_3d()
	player.finished.connect(player.queue_free)
	player.play(context.from_position)

## Plays a stream that persists through scene changes by attaching to [member SceneTree.root]. See [AudioLib.PlayContext].
##[br][br][note]Useful for sounds triggered right before the scene will change.[/note]
static func play_persistent_3d(context: PlayContext) -> void:
	context.parent = (Engine.get_main_loop() as SceneTree).root
	play_3d(context)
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
	## Scene to instantiate, containing an [AudioStreamPlayer], [AudioStreamPlayer2D], or [AudioStreamPlayer3D].
	var scene: PackedScene
	## Process mode to use for the stream player.
	var process_mode: Node.ProcessMode = Node.PROCESS_MODE_INHERIT
	## The parent of the stream player.
	var parent: Node
	## Whether setting position sets global or local position.
	var is_global_position: bool = false
	## Position used for 2D audio. See also [member is_global_position].
	var position_2d: Vector2 = Vector2.ZERO
	## Position used for 3D audio. See also [member is_global_position].
	var position_3d: Vector3 = Vector3.ZERO
	
	
	func _init(p_stream: AudioStream, p_volume_db: float = 0.0, p_from_position: float = 0.0, p_bus: StringName = &"Master", p_scene: PackedScene = null) -> void:
		stream = p_stream
		volume_db = p_volume_db
		from_position = p_from_position
		bus = p_bus
		scene = p_scene
	
	
	## Returns a newly created [AudioStreamPlayer], according to this context's properties.
	func get_stream_player() -> AudioStreamPlayer:
		var player: AudioStreamPlayer = scene.instantiate() if scene else AudioStreamPlayer.new()
		if stream: player.stream = stream
		player.volume_db = volume_db
		player.bus = bus
		player.process_mode = process_mode
		if parent: parent.add_child(player)
		return player
	
	## Returns a newly created [AudioStreamPlayer2D], according to this context's properties.
	func get_stream_player_2d() -> AudioStreamPlayer2D:
		var player: AudioStreamPlayer2D = scene.instantiate() if scene else AudioStreamPlayer2D.new()
		if stream: player.stream = stream
		player.volume_db = volume_db
		player.bus = bus
		player.process_mode = process_mode
		if parent: parent.add_child(player)
		if is_global_position: player.global_position = position_2d
		else: player.position = position_2d
		return player
	
	## Returns a newly created [AudioStreamPlayer3D], according to this context's properties.
	func get_stream_player_3d() -> AudioStreamPlayer3D:
		var player: AudioStreamPlayer3D = scene.instantiate() if scene else AudioStreamPlayer3D.new()
		if stream: player.stream = stream
		player.volume_db = volume_db
		player.bus = bus
		player.process_mode = process_mode
		if parent: parent.add_child(player)
		if is_global_position: player.global_position = position_3d
		else: player.position = position_3d
		return player
#endregion classes
