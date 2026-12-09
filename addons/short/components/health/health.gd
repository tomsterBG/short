# IMPORTANT:
# Make it performant and useful in many places.
# Type all variables, parameters and returns.
# Keep complete documentation.
# NOTE:
# A long chain of shields may cause a stack overflow. Fixing this may not be worth it in benefit/complexity.
# TODO:
# IDEAS:
# - More signals: shield_changed(is_cyclic: bool).
# - Shield methods? what if revive() would propagate through all shields.
# - Add an automatically updated variable shield_of or parent_health or parent_of, it holds the health this shield is a shield of.
# BAD IDEAS:
# - Heal() can recursively heal shields.
# - More signals: damaged(DamageResult), healed(HealResult).
# - free_owner_on_death: might be useless.

## Health for anything that can live and die.
##
## Widely applicable for most health stuff. See also [HealthRegen].
##[br][br][b]Note:[/b] Can have a shield, and that shield can have its own shield!
##[br][br][b]Note:[/b] This overrides [method Node._get_configuration_warnings]. Use [code]super()[/code] if you want to extend the same method.
##[br][br][b]Note:[/b] This assumes that the [Convert] class exists.

@tool
@icon("health.svg")
class_name Health extends Node


#region signals
## Emitted on death. See [member is_dead].
signal died()

## Emitted when [member health] changes. Positive [param difference] means healed, negative means damaged.
signal health_changed(difference: float)

## Emitted when [member max_health] changes. Positive [param difference] means increased, negative means decreased.
signal max_health_changed(difference: float)

## Emitted when [member health] reaches [member max_health].
signal health_reached_max()
#endregion signals


#region enums
## Controls the order in which resistances are applied. 
enum ResistanceOrder {
	## First reduce damage by [member resistance_percent], then by [member resistance_flat].
	##[br][br][b]Note:[/b] This resists more damage if [member resistance_percent] is not [code]0[/code].
	PERCENT_FLAT,
	## First reduce damage by [member resistance_flat], then by [member resistance_percent].
	##[br][br][b]Note:[/b] This resists less damage if [member resistance_percent] is not [code]0[/code].
	FLAT_PERCENT,
}
#endregion enums


#region constants
## Useful for methods with a [param set_health_0] parameter such as [method kill].
const SET_HEALTH_0 = true

## Useful for methods with a [param set_health_max] parameter such as [method revive].
const SET_HEALTH_MAX = true

## Useful for methods with a [param recursive] parameter such as [method damage], [method kill] and [method revive].
const RECURSIVE = true
#endregion constants


#region variables
	#region health
@export_group("Health")

## Clamped between [code]0[/code] and [member max_health]. If this reaches [code]0[/code], [method kill] is called.
@export var health := 100.0: set = set_health

## Can't be less than [code]0[/code] because of [member health]. If this reaches [code]0[/code], [member health] will also reach [code]0[/code].
@export var max_health := 100.0: set = set_max_health
	#endregion health

	#region resistances
@export_group("Resistance", "resistance_")

## Toggles resistance.
@export_custom(PROPERTY_HINT_GROUP_ENABLE, "") var resistance_enabled := false

## Reduces incoming damage by this number. Used when calling [method damage] and ignored when setting [member health] directly.
@export var resistance_flat := 0.0: set = set_resistance_flat

## Reduces incoming damage by this percent. Used when calling [method damage] and ignored when setting [member health] directly.
@export var resistance_percent := 0.0: set = set_resistance_percent

## Controls the order in which [member resistance_flat] and [member resistance_percent] are applied. See [enum ResistanceOrder].
@export var resistance_order := ResistanceOrder.PERCENT_FLAT
	#endregion resistances

	#region shield
@export_group("Shield", "shield_")

## Optional. If there's a shield, [member shield_absorb_ratio] of incoming [method damage] first goes through it. Useful for games with shields that guard your [member health]. See [method make_shield].
##[br][br][b]Note:[/b] The shield can have its own shield! ([code]caution[/code]: don't make circular dependencies)
@export var shield: Health: set = set_shield

## Proportion of incoming [method damage] routed through [member shield] (from [code]0.0[/code] to [code]1.0[/code]). Remaining damage goes directly to this [Health].
@export_range(0.0, 1.0) var shield_absorb_ratio: float = 1.0: set = set_shield_absorb_ratio
	#endregion shield

	#region other
@export_group("Other")

## If this is [code]false[/code], [member is_dead] can't become [code]true[/code]. Useful for a constantly depleted [member shield].
@export var can_die := true: set = set_can_die

## If this is [code]true[/code], it emits [signal died], but only if it was [code]false[/code]. See [method kill] and [method revive].
var is_dead := false: set = set_is_dead

## Syntax sugar for ![member is_dead].
var is_alive: bool: get = get_is_alive
	#endregion other
#endregion variables


#region setters
func set_health(value: float) -> void:
	value = clamp(value, 0.0, max_health)
	if health != value:
		health_changed.emit(value - health)
		if value == max_health: health_reached_max.emit()
	health = value
	if health <= 0: kill()

func set_max_health(value: float) -> void:
	value = max(value, 0.0)
	if max_health != value:
		max_health_changed.emit(value - max_health)
	max_health = value
	set_health(health)

func set_shield(value: Health) -> void:
	var old_shield := shield
	shield = value
	if are_shields_cyclic():
		# Prevent cyclic chain from forming in the first place.
		shield = old_shield
	if Engine.is_editor_hint(): update_configuration_warnings()

func set_shield_absorb_ratio(value: float) -> void:
	shield_absorb_ratio = clampf(value, 0.0, 1.0)

func set_can_die(value: bool) -> void:
	can_die = value
	set_is_dead(is_dead)

func set_is_dead(value: bool) -> void:
	if !can_die: is_dead = false; return
	if !is_dead and value:
		died.emit()
	is_dead = value

func set_resistance_flat(value: float) -> void:
	resistance_flat = max(value, 0.0)

func set_resistance_percent(value: float) -> void:
	resistance_percent = clamp(value, 0.0, 100.0)
#endregion setters


#region getters
## Represents the fullness of [member health] in [member max_health] as a percent from [code]0[/code] to [code]100[/code].
func get_health_percent() -> float:
	return Convert.ratio_to_percent(get_health_ratio())

## Represents the fullness of [member health] in [member max_health] as a unit from [code]0[/code] to [code]1[/code].
func get_health_ratio() -> float:
	if max_health == 0.0: return 0.0
	return health / max_health

## Returns missing [member health] from [member max_health].
func get_missing_health() -> float:
	return max_health - health

## Returns [member health], plus all [member shield] health if [param recursive] is [code]true[/code].
func get_total_health(recursive := false) -> float:
	if recursive and shield:
		return health + shield.get_total_health(recursive)
	return health

func get_is_alive() -> bool:
	return !is_dead

## Returns unapplied damage after flat and percent resistances in the order of [member resistance_order]. Respects [member resistance_enabled]. Used by [method damage].
func get_damage_after_resistance(value: float) -> float:
	if !resistance_enabled: return max(value, 0.0)
	if resistance_order == ResistanceOrder.PERCENT_FLAT:
		return max((value * Convert.percent_to_ratio(100.0 - resistance_percent)) - resistance_flat, 0.0)
	else:
		return max(value - resistance_flat, 0.0) * Convert.percent_to_ratio(100.0 - resistance_percent)
#endregion getters


#region methods
## Damages this [Health]. Prevents negative damage. Applies resistances with [method get_damage_after_resistance]. If [param recursive] is [code]true[/code], [member shield] intercepts [member shield_absorb_ratio] of the damage before damaging this [Health].
func damage(value: float, recursive := false) -> DamageResult:
	var shield_result := DamageResult.new()
	if recursive and shield and shield.health > 0.0 and shield_absorb_ratio > 0.0:
		var shield_input := value * shield_absorb_ratio
		shield_result = shield.damage(shield_input, recursive)
		value = (value - shield_input) + shield_result.remaining_damage
	var clamped_damage := maxf(value, 0.0)
	var damage_after_resistance := get_damage_after_resistance(clamped_damage)
	var old_health := health
	health -= damage_after_resistance
	
	var damage_result := DamageResult.new()
	damage_result.shield_result = shield_result
	damage_result.taken_damage = old_health - health
	damage_result.remaining_damage = damage_after_resistance - damage_result.taken_damage
	damage_result.resisted_damage = clamped_damage - damage_after_resistance
	return damage_result

## Heals this [Health]. Prevents negative heal.
func heal(value: float) -> HealResult:
	var heal_after_clamp := maxf(value, 0.0)
	var old_health := health
	health += heal_after_clamp
	
	var result := HealResult.new()
	result.healed_health = health - old_health
	result.remaining_heal = heal_after_clamp - result.healed_health
	return result

## Kills this [Health]. If [param set_health_0] is [code]true[/code], [member health] will be set to [code]0[/code]. If [param recursive] is [code]true[/code], each [member shield] will also call [method kill].
func kill(set_health_0 := false, recursive := false) -> void:
	is_dead = true
	if set_health_0: health = 0.0
	if recursive and shield:
		shield.kill(set_health_0, recursive)

## Revives this [Health]. If [param set_health_max] is [code]true[/code], [member health] will be set to [member max_health]. If [param recursive] is [code]true[/code], each [member shield] will also call [method revive].
func revive(set_health_max := false, recursive := false) -> void:
	is_dead = false
	if set_health_max: health = max_health
	if recursive and shield:
		shield.revive(set_health_max, recursive)

## Returns [code]true[/code] if you managed to make cyclic [member shield] dependencies.
##[br][br][b]Note:[/b] The scene tree will show a warning.
##[br][br][b]Note:[/b] [member shield] will revert itself if this returns [code]true[/code], but you never know.
func are_shields_cyclic() -> bool:
	var shields := [self]
	var current_shield := shield
	while current_shield:
		if shields.has(current_shield): return true
		shields.append(current_shield)
		current_shield = current_shield.shield
	return false

## Makes a new [member shield] as child of [Health] and returns it. Sets its [member can_die] to [code]false[/code] because shields are supposed to lose health and not die. The parameter sets [member max_health] and [member health].
func make_shield(shield_health := max_health) -> Health:
	var new_shield := Health.new(shield_health)
	shield = new_shield
	add_child(new_shield)
	new_shield.can_die = false
	return new_shield
#endregion methods


#region virtual
func _init(p_max_health := max_health) -> void:
	max_health = p_max_health
	health = p_max_health

func _get_configuration_warnings() -> PackedStringArray:
	var warnings: PackedStringArray
	if are_shields_cyclic():
		warnings.append("Cyclic shields.")
	return warnings
#endregion virtual


#region classes
## The result returned by [method Health.damage].
class DamageResult:
	## If [member Health.shield] is set, its [method Health.damage] method is called and this is what it returns.
	var shield_result: DamageResult
	## The damage taken by this [Health].
	var taken_damage: float
	## The remaining damage. If this is a [member Health.shield], its parent [Health] will take the damage.
	var remaining_damage: float
	## The damage prevented by resistances on this [Health].
	var resisted_damage: float

## The result returned by [method Health.heal].
class HealResult:
	## The heal taken by this [Health].
	var healed_health: float
	## The remaining heal.
	var remaining_heal: float
#endregion classes
