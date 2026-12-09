extends GutTest


#region variables
var original_master_volume: float = 1.0
var original_master_mute: bool = false
#endregion variables


#region virtual
func before_each() -> void:
	original_master_volume = AudioLib.get_bus_volume_linear(&"Master")
	original_master_mute = AudioLib.is_bus_mute(&"Master")

func after_each() -> void:
	AudioLib.set_bus_volume_linear(&"Master", original_master_volume)
	AudioLib.set_bus_mute(&"Master", original_master_mute)
#endregion virtual


#region tests
func test_play_context_initial_values() -> void:
	var stream := AudioStreamWAV.new()
	var context := AudioLib.PlayContext.new(stream)
	assert_eq(context.stream, stream)
	assert_eq(context.bus, &"Master")
	assert_eq(context.volume_db, 0.0)
	assert_eq(context.from_position, 0.0)
	assert_eq(context.scene, AudioLib.AUDIO_STREAM_PLAYER_SCENE)

func test_play_persistent() -> void:
	var stream := AudioStreamWAV.new()
	var context := AudioLib.PlayContext.new(stream, -6.0, 0.25)
	var root := get_tree().root
	var count_before := root.get_child_count()
	
	AudioLib.play_persistent(context)
	assert_eq(root.get_child_count(), count_before + 1)
	
	var player := root.get_child(root.get_child_count() - 1) as AudioStreamPlayer
	assert_not_null(player)
	assert_eq(player.stream, stream)
	assert_eq(player.bus, &"Master")
	assert_eq(player.volume_db, -6.0)
	assert_true(player.finished.is_connected(player.queue_free))
	player.free()

func test_play() -> void:
	var parent := Node.new()
	add_child_autofree(parent)
	var stream := AudioStreamWAV.new()
	var context := AudioLib.PlayContext.new(stream, -3.0, 0.1)
	
	AudioLib.play(parent, context)
	assert_eq(parent.get_child_count(), 1)
	
	var player := parent.get_child(0) as AudioStreamPlayer
	assert_not_null(player)
	assert_eq(player.stream, stream)
	assert_eq(player.bus, &"Master")
	assert_eq(player.volume_db, -3.0)
	assert_true(player.finished.is_connected(player.queue_free))

func test_bus_volume_linear() -> void:
	AudioLib.set_bus_volume_linear(&"Master", 0.5)
	assert_almost_eq(AudioLib.get_bus_volume_linear(&"Master"), 0.5, GConst.ERROR_INTERVAL)
	AudioLib.set_bus_volume_linear(&"Master", 0.0)
	assert_almost_eq(AudioLib.get_bus_volume_linear(&"Master"), 0.0, GConst.ERROR_INTERVAL)

func test_bus_mute() -> void:
	AudioLib.set_bus_mute(&"Master", true)
	assert_true(AudioLib.is_bus_mute(&"Master"))
	AudioLib.set_bus_mute(&"Master", false)
	assert_false(AudioLib.is_bus_mute(&"Master"))

func test_get_bus_peak_volume_linear() -> void:
	var peak := AudioLib.get_bus_peak_volume_linear(&"Master")
	assert_true(is_finite(peak))
	assert_gte(peak, 0.0)
#endregion tests
