## A 2D camera that can be controlled by input actions.
##
## Features movement via input actions, mouse dragging to pan (with optional bounds), zooming (with optional offset and limits), rotation, and decaying camera shake.
##[br]Each feature is toggleable in the inspector and in code.

@tool
class_name ShortCamera2D extends Camera2D


#region variables
@export_group("Move", "move_")

## Enables moving the camera via input actions.
@export_custom(PROPERTY_HINT_GROUP_ENABLE, "") var move_on: bool = false: set = set_move_on

## Movement speed in [code]pixels/second[/code] at zoom 1.0. Can't be negative.
@export_custom(PROPERTY_HINT_NONE, "suffix:px/s") var move_speed: float = 600.0: set = set_move_speed

## If [code]true[/code], movement directions rotate to match the camera view rotation.
@export var move_in_view_space: bool = true

## Action for moving left.
@export_custom(PROPERTY_HINT_INPUT_NAME, "") var move_left: StringName = &"": set = set_move_left

## Action for moving right.
@export_custom(PROPERTY_HINT_INPUT_NAME, "") var move_right: StringName = &"": set = set_move_right

## Action for moving up.
@export_custom(PROPERTY_HINT_INPUT_NAME, "") var move_up: StringName = &"": set = set_move_up

## Action for moving down.
@export_custom(PROPERTY_HINT_INPUT_NAME, "") var move_down: StringName = &"": set = set_move_down

@export_subgroup("Speed Modifiers", "move_")

## Enables move speed modifiers via input actions.
@export_custom(PROPERTY_HINT_GROUP_ENABLE, "") var move_speed_on: bool = false: set = set_move_speed_on

## Action for moving faster.
@export_custom(PROPERTY_HINT_INPUT_NAME, "") var move_faster: StringName = &"": set = set_move_faster

## Action for moving slower.
@export_custom(PROPERTY_HINT_INPUT_NAME, "") var move_slower: StringName = &"": set = set_move_slower

## Move speed multiplier when moving faster.
@export_custom(PROPERTY_HINT_NONE, "suffix:x") var move_speed_fast: float = 2.0

## Move speed multiplier when moving slower.
@export_custom(PROPERTY_HINT_NONE, "suffix:x") var move_speed_slow: float = 0.5

@export_group("Pan", "pan_")

## Enables mouse drag-panning.
@export_custom(PROPERTY_HINT_GROUP_ENABLE, "") var pan_on: bool = false: set = set_pan_on

## Mouse buttons used to drag the camera.
@export_flags("Left:1", "Right:2", "Middle:4", "Extra 1:128", "Extra 2:256") var pan_mouse_mask: int = MOUSE_BUTTON_MASK_RIGHT: set = set_pan_mouse_mask

## If [code]true[/code], mouse drag deltas rotate to match the camera view rotation. Disable when panning [member Camera2D.offset] or custom intermediate values.
@export var pan_in_view_space: bool = true

## Controls which [Vector2] property is modified by panning. Default [member Node2D.position].
@export var pan_property: StringName = &"position": set = set_pan_property

@export_subgroup("Pan Limits", "pan_")

## Enables clamping [member pan_property] inside [member pan_limit_rect] when panning.
@export_custom(PROPERTY_HINT_GROUP_ENABLE, "") var pan_limit_on: bool = false: set = set_pan_limit_on

## Bounds used to clamp [member pan_property] when [member pan_limit_on] is [code]true[/code].
@export var pan_limit_rect: Rect2 = Rect2(): set = set_pan_limit_rect

@export_group("Zoom", "zoom_")

## Enables stepped zooming via input actions.
@export_custom(PROPERTY_HINT_GROUP_ENABLE, "") var zoom_on: bool = false: set = set_zoom_on

## Multiplier applied per zoom step.
@export_custom(PROPERTY_HINT_NONE, "suffix:x") var zoom_factor: float = 1.2: set = set_zoom_factor

## If [code]true[/code], zooming keeps the mouse cursor pointing at the same position.
@export var zoom_to_mouse: bool = true

## Action for zooming in.
@export_custom(PROPERTY_HINT_INPUT_NAME, "") var zoom_in: StringName = &"": set = set_zoom_in

## Action for zooming out.
@export_custom(PROPERTY_HINT_INPUT_NAME, "") var zoom_out: StringName = &"": set = set_zoom_out

## Controls which property is modified by zoom actions. Default [member Camera2D.zoom].
@export var zoom_property: StringName = &"zoom": set = set_zoom_property

## Reversible runtime/animation additive offset applied to [member zoom_property] without altering base zoom. Not stored in saved scenes.
##[br][br][b]Note:[/b] Useful for audio-reactive zoom, sine pulses, or temporary zoom effects.
@export var zoom_offset: Vector2 = Vector2.ZERO: set = set_zoom_offset

@export_subgroup("Zoom Limits", "zoom_")

## Enables zoom limits.
@export_custom(PROPERTY_HINT_GROUP_ENABLE, "") var zoom_limit_on: bool = false: set = set_zoom_limit_on

## Minimum zoom limits.
@export var zoom_min: Vector2 = Vector2(0.1, 0.1): set = set_zoom_min

## Maximum zoom limits.
@export var zoom_max: Vector2 = Vector2(10.0, 10.0): set = set_zoom_max

@export_group("Rotate", "rotate_")

## Enables rotating the camera via input actions.
@export_custom(PROPERTY_HINT_GROUP_ENABLE, "") var rotate_on: bool = false: set = set_rotate_on

## Rotation speed in [code]radians/second[/code].
@export_custom(PROPERTY_HINT_NONE, "suffix:rad/s") var rotate_speed: float = PI / 2.0

## Action for rotating counter-clockwise.
@export_custom(PROPERTY_HINT_INPUT_NAME, "") var rotate_left: StringName = &"": set = set_rotate_left

## Action for rotating clockwise.
@export_custom(PROPERTY_HINT_INPUT_NAME, "") var rotate_right: StringName = &"": set = set_rotate_right

@export_group("Shake", "shake_")

## Enables camera shake via [method shake]. Disabling immediately clears active shake.
@export_custom(PROPERTY_HINT_GROUP_ENABLE, "") var shake_on: bool = true: set = set_shake_on

var _zoom_base: Vector2 = Vector2.ONE
var _zoom_base_initialized: bool = false
var _applied_zoom_offset: Vector2 = Vector2.ZERO
var _last_zoom_written: Vector2 = Vector2.ZERO

var _shake_strength: float = 0.0
var _shake_duration: float = 0.0
var _shake_time_left: float = 0.0
var _applied_shake_offset: Vector2 = Vector2.ZERO
var _shake_rng: RandomNumberGenerator = RandomNumberGenerator.new()
#endregion variables


#region setters
func set_move_on(value: bool) -> void:
	move_on = value
	if Engine.is_editor_hint(): update_configuration_warnings()

func set_move_speed(value: float) -> void:
	move_speed = maxf(value, 0.0)

func set_move_left(value: StringName) -> void:
	move_left = value
	if Engine.is_editor_hint(): update_configuration_warnings()

func set_move_right(value: StringName) -> void:
	move_right = value
	if Engine.is_editor_hint(): update_configuration_warnings()

func set_move_up(value: StringName) -> void:
	move_up = value
	if Engine.is_editor_hint(): update_configuration_warnings()

func set_move_down(value: StringName) -> void:
	move_down = value
	if Engine.is_editor_hint(): update_configuration_warnings()

func set_move_speed_on(value: bool) -> void:
	move_speed_on = value
	if Engine.is_editor_hint(): update_configuration_warnings()

func set_move_faster(value: StringName) -> void:
	move_faster = value
	if Engine.is_editor_hint(): update_configuration_warnings()

func set_move_slower(value: StringName) -> void:
	move_slower = value
	if Engine.is_editor_hint(): update_configuration_warnings()

func set_pan_on(value: bool) -> void:
	pan_on = value
	if Engine.is_editor_hint(): update_configuration_warnings()

func set_pan_mouse_mask(value: int) -> void:
	pan_mouse_mask = value
	if Engine.is_editor_hint(): update_configuration_warnings()

func set_pan_property(value: StringName) -> void:
	pan_property = value
	if Engine.is_editor_hint(): update_configuration_warnings()

func set_pan_limit_on(value: bool) -> void:
	pan_limit_on = value
	if Engine.is_editor_hint(): update_configuration_warnings()

func set_pan_limit_rect(value: Rect2) -> void:
	pan_limit_rect = value
	if Engine.is_editor_hint(): update_configuration_warnings()

func set_zoom_on(value: bool) -> void:
	zoom_on = value
	if Engine.is_editor_hint(): update_configuration_warnings()

func set_zoom_factor(value: float) -> void:
	zoom_factor = maxf(value, 1.001)

func set_zoom_in(value: StringName) -> void:
	zoom_in = value
	if Engine.is_editor_hint(): update_configuration_warnings()

func set_zoom_out(value: StringName) -> void:
	zoom_out = value
	if Engine.is_editor_hint(): update_configuration_warnings()

func set_zoom_property(value: StringName) -> void:
	zoom_property = value
	_zoom_base_initialized = false
	if Engine.is_editor_hint(): update_configuration_warnings()

func set_zoom_offset(value: Vector2) -> void:
	if typeof(get(zoom_property)) != TYPE_VECTOR2:
		zoom_offset = value
		return
	var current_zoom: Vector2 = get(zoom_property) as Vector2
	if !_zoom_base_initialized or current_zoom != _last_zoom_written:
		_zoom_base = current_zoom - _applied_zoom_offset
		_zoom_base_initialized = true
	zoom_offset = value
	_applied_zoom_offset = value
	var new_zoom: Vector2 = (_zoom_base + zoom_offset).max(Vector2(0.001, 0.001))
	_last_zoom_written = new_zoom
	self[zoom_property] = new_zoom

func set_zoom_limit_on(value: bool) -> void:
	zoom_limit_on = value
	if Engine.is_editor_hint(): update_configuration_warnings()

func set_zoom_min(value: Vector2) -> void:
	zoom_min = value
	if Engine.is_editor_hint(): update_configuration_warnings()

func set_zoom_max(value: Vector2) -> void:
	zoom_max = value
	if Engine.is_editor_hint(): update_configuration_warnings()

func set_rotate_on(value: bool) -> void:
	rotate_on = value
	if Engine.is_editor_hint(): update_configuration_warnings()

func set_rotate_left(value: StringName) -> void:
	rotate_left = value
	if Engine.is_editor_hint(): update_configuration_warnings()

func set_rotate_right(value: StringName) -> void:
	rotate_right = value
	if Engine.is_editor_hint(): update_configuration_warnings()

func set_shake_on(value: bool) -> void:
	shake_on = value
	if !shake_on:
		offset -= _applied_shake_offset
		_applied_shake_offset = Vector2.ZERO
		_shake_time_left = 0.0
		_shake_strength = 0.0
		_shake_duration = 0.0
#endregion setters


#region getters
## Calculates desired movement vector normalized to 1.
func get_move_direction() -> Vector2:
	var result: Vector2 = Vector2.ZERO
	if move_up: result += Vector2.UP * Input.get_action_strength(move_up)
	if move_down: result += Vector2.DOWN * Input.get_action_strength(move_down)
	if move_left: result += Vector2.LEFT * Input.get_action_strength(move_left)
	if move_right: result += Vector2.RIGHT * Input.get_action_strength(move_right)
	if result.length() > 1.0:
		result = result.normalized()
	return result

## Calculates desired movement speed multiplier.
func get_move_speed_multi() -> float:
	var result: float = 1.0
	if move_speed_on:
		if move_faster and Input.is_action_pressed(move_faster):
			result *= move_speed_fast
		if move_slower and Input.is_action_pressed(move_slower):
			result *= move_speed_slow
	return result

## Calculates desired rotation direction (-1.0 for counter-clockwise, 1.0 for clockwise).
func get_rotate_direction() -> float:
	var result: float = 0.0
	if rotate_left: result -= Input.get_action_strength(rotate_left)
	if rotate_right: result += Input.get_action_strength(rotate_right)
	return result
#endregion getters


#region methods
## Zooms in by [member zoom_factor].
func do_zoom_in(should_zoom_to_mouse: bool = zoom_to_mouse) -> void:
	_apply_zoom(zoom_factor, should_zoom_to_mouse)

## Zooms out by [member zoom_factor].
func do_zoom_out(should_zoom_to_mouse: bool = zoom_to_mouse) -> void:
	_apply_zoom(1.0 / zoom_factor, should_zoom_to_mouse)

## Returns [code]true[/code] if camera shake is currently active.
func is_shaking() -> bool:
	return _shake_time_left > 0.0

## Starts a decaying camera shake on [member Camera2D.offset] with [param strength] pixels for [param duration] seconds. Ignores weaker shakes while a stronger one is active.
func shake(strength: float, duration: float) -> void:
	if !shake_on or strength <= 0.0 or duration <= 0.0: return
	if is_shaking() and strength < _shake_strength * _shake_time_left / _shake_duration:
		return
	_shake_strength = strength
	_shake_duration = duration
	_shake_time_left = duration

## Advances active camera shake by [param delta] seconds without altering [member Node2D.position].
func simulate_shake(delta: float) -> void:
	if !is_shaking() or delta <= 0.0: return
	_shake_time_left = maxf(0.0, _shake_time_left - delta)
	var new_shake: Vector2 = Vector2.ZERO
	if _shake_time_left > 0.0:
		var amplitude: float = _shake_strength * _shake_time_left / _shake_duration
		new_shake = Vector2(_shake_rng.randf_range(-amplitude, amplitude), _shake_rng.randf_range(-amplitude, amplitude))
	else:
		_shake_strength = 0.0
	offset += new_shake - _applied_shake_offset
	_applied_shake_offset = new_shake
#endregion methods


#region virtual
func _validate_property(property: Dictionary) -> void:
	if property.name == &"zoom_offset":
		property.usage &= ~PROPERTY_USAGE_STORAGE

func _set(property: StringName, _value: Variant) -> bool:
	if !Engine.is_editor_hint(): return false
	if property == &"ignore_rotation":
		update_configuration_warnings()
	return false

func _unhandled_input(event: InputEvent) -> void:
	if Engine.is_editor_hint(): return
	
	if zoom_on:
		if zoom_in and event.is_action_pressed(zoom_in):
			do_zoom_in(zoom_to_mouse)
		elif zoom_out and event.is_action_pressed(zoom_out):
			do_zoom_out(zoom_to_mouse)
	
	if pan_on and event is InputEventMouseMotion:
		if (Input.get_mouse_button_mask() & pan_mouse_mask) != 0:
			_apply_pan((event as InputEventMouseMotion).relative)

func _process(delta: float) -> void:
	if Engine.is_editor_hint(): return
	
	simulate_shake(delta)
	
	if rotate_on:
		var rotate_direction: float = get_rotate_direction()
		if rotate_direction != 0.0:
			rotation += rotate_direction * rotate_speed * delta
	
	if move_on:
		var direction: Vector2 = get_move_direction()
		if !direction.is_zero_approx():
			if move_in_view_space and not ignore_rotation and rotation != 0.0:
				direction = direction.rotated(rotation)
			position += (direction * move_speed * get_move_speed_multi() * delta) / zoom

func _get_configuration_warnings() -> PackedStringArray:
	var warnings: PackedStringArray = []
	
	if move_on:
		if move_left == &"" and move_right == &"" and move_up == &"" and move_down == &"":
			warnings.append("Move is on, but all move actions are empty.")
		if move_speed_on and move_faster == &"" and move_slower == &"":
			warnings.append("Move speed modifiers are on, but both modifier actions are empty.")
	
	if pan_on:
		if pan_mouse_mask == 0:
			warnings.append("Pan is on, but pan_mouse_mask has no buttons selected.")
		if typeof(get(pan_property)) != TYPE_VECTOR2:
			warnings.append("pan_property isn't a Vector2.")
		if pan_limit_on and (pan_limit_rect.size.x < 0.0 or pan_limit_rect.size.y < 0.0):
			warnings.append("pan_limit_rect has negative size.")
	
	if zoom_on:
		if zoom_in == &"" and zoom_out == &"":
			warnings.append("Zoom is on, but both zoom actions are empty.")
		if typeof(get(zoom_property)) != TYPE_VECTOR2:
			warnings.append("zoom_property isn't a Vector2.")
		if zoom_limit_on and (zoom_min.x >= zoom_max.x or zoom_min.y >= zoom_max.y):
			warnings.append("Zoom limits are inverted or equal.")
	
	if rotate_on:
		if ignore_rotation:
			warnings.append("Rotate is on, but ignore_rotation is on too.")
		if rotate_left == &"" and rotate_right == &"":
			warnings.append("Rotate is on, but both rotate actions are empty.")
	
	return warnings
#endregion virtual


#region internal
func _apply_pan(relative_mouse_delta: Vector2) -> void:
	if typeof(get(pan_property)) != TYPE_VECTOR2: return
	var mouse_delta: Vector2 = relative_mouse_delta / zoom
	if pan_in_view_space and not ignore_rotation and rotation != 0.0:
		mouse_delta = mouse_delta.rotated(rotation)
	var new_pan: Vector2 = (get(pan_property) as Vector2) - mouse_delta
	if pan_limit_on and pan_limit_rect.size.x >= 0.0 and pan_limit_rect.size.y >= 0.0:
		new_pan = new_pan.clamp(pan_limit_rect.position, pan_limit_rect.end)
	self[pan_property] = new_pan

func _apply_zoom(zoom_multi: float, should_zoom_to_mouse: bool) -> void:
	if typeof(get(zoom_property)) != TYPE_VECTOR2: return
	var old_zoom: Vector2 = get(zoom_property) as Vector2
	if !_zoom_base_initialized or old_zoom != _last_zoom_written:
		_zoom_base = old_zoom - _applied_zoom_offset
		_zoom_base_initialized = true
	var new_base: Vector2 = _zoom_base * zoom_multi
	if zoom_limit_on:
		new_base = new_base.clamp(zoom_min, zoom_max)
	var new_zoom: Vector2 = (new_base + zoom_offset).max(Vector2(0.001, 0.001))
	if new_zoom == old_zoom and new_base == _zoom_base: return
	
	_zoom_base = new_base
	_applied_zoom_offset = zoom_offset
	_last_zoom_written = new_zoom
	
	if should_zoom_to_mouse and new_zoom != old_zoom:
		var screen_offset: Vector2 = get_viewport().get_mouse_position()
		if anchor_mode == ANCHOR_MODE_DRAG_CENTER:
			screen_offset -= get_viewport_rect().size * 0.5
		var pos_delta: Vector2 = screen_offset / old_zoom - screen_offset / new_zoom
		if not ignore_rotation and rotation != 0.0:
			pos_delta = pos_delta.rotated(rotation)
		position += pos_delta
	
	self[zoom_property] = new_zoom
#endregion internal
