# NOTE:
# The timing accuracy greatly increased when i replaced awaits with gut's wait methods and used Time.get_ticks_usec() to account for code execution delays.
# TODO:
# - Test regen more.
# IDEAS:
# - Time-dependent testing should happen with Time.get_ticks_msec() for a solid timeframe, preventing accumulation of per-frame delay.

extends GutTest


#region variables
var health: Health
var health_regen: HealthRegen
#endregion variables


#region virtual
func before_each():
	health = Health.new()
	health_regen = HealthRegen.new()
	add_child_autofree(health)
	add_child_autofree(health_regen)
	watch_signals(health)
	watch_signals(health_regen)
	
	health_regen.health = health
#endregion virtual


#region tests
func test_initial_values():
	assert_eq(health_regen.health, health, "Health from before each.")
	assert_eq(health_regen.regen_enabled, true, "Regen is on.")
	assert_eq(health_regen.regen_in_editor, false, "Regen in editor is off.")
	assert_eq(health_regen.regen_in__process, true, "Regen in _process is on.")
	assert_eq(health_regen.regen_per_second, 0.0, "Regen per second is 0.")
	assert_eq(health_regen.regen_when_dead, false, "Regen when dead is off.")
	assert_eq(health_regen.regen_pause_length, 0.0, "Regen pause length is 0.")
	assert_eq(health_regen.regen_pause_when_damaged, true, "Regen pauses when health is damaged.")
	assert_eq(health_regen.regen_pause_time_left, 0.0, "No regen pause time.")

func test_initial_method_values():
	assert_eq(health_regen.get_seconds_for_full_regen(), INF, "Won't regen.")
	assert_false(health_regen.is_regen_paused(), "Regen is not paused.")

func test_value_clamping():
	health_regen.regen_pause_time_left = -1.0
	assert_eq(health_regen.regen_pause_time_left, 0.0, "Pause_time_left can't be negative.")
	health_regen.regen_pause_time_left = 2.0
	assert_eq(health_regen.regen_pause_time_left, health_regen.regen_pause_length, "Can't set pause_time_left above pause_length.")

func test_regen_pause_time_left():
	health_regen.regen_pause_length = 1.0
	health_regen.pause_regen()
	assert_eq(health_regen.regen_pause_time_left, health_regen.regen_pause_length, "Paused for 1 second.")

func test_get_seconds_for_full_regen():
	health_regen.regen_per_second = health.max_health / 2.0
	assert_eq(health_regen.get_seconds_for_full_regen(), 2.0, "Full in 2 seconds.")
	health_regen.regen_enabled = false
	assert_eq(health_regen.get_seconds_for_full_regen(), INF, "Won't regen.")
	health_regen.regen_enabled = true
	health_regen.health = null
	assert_eq(health_regen.get_seconds_for_full_regen(), INF, "Won't regen without health.")

func test_get_time_since_pause():
	health_regen.regen_in__process = false
	health_regen.regen_pause_length = 1.0
	health_regen.pause_regen()
	assert_eq(health_regen.get_time_since_pause(), 0.0, "No time since pause.")
	health_regen.regen_per_second = 1.0
	health_regen.simulate_regen(1.0)
	assert_eq(health_regen.get_time_since_pause(), 1.0, "A second since pause.")

func test_is_regen_paused():
	health_regen.pause_regen()
	assert_false(health_regen.is_regen_paused(), "Regen is not paused.")
	health_regen.regen_per_second = 1.0
	health_regen.regen_pause_length = 1.0
	health_regen.pause_regen()
	assert_true(health_regen.is_regen_paused(), "Regen is paused.")
	health_regen.simulate_regen(2.0)
	assert_false(health_regen.is_regen_paused(), "Regen is not paused.")

func test_regen_per_second():
	health_regen.regen_in__process = false
	health_regen.regen_per_second = 90.0
	health.damage(90)
	var result := health_regen.simulate_regen(0.5)
	assert_true(result.success, "Regenerated.")
	assert_eq(result.heal_result.healed_health, 45.0, "Regenerated 45.")
	assert_eq(health.health, 55.0, "Half regenerated.")
	result = health_regen.simulate_regen(0.5)
	assert_eq(result.heal_result.healed_health, 45.0, "Regenerated 45.")
	assert_eq(health.health, health.max_health, "Fully regenerated.")

func test_regen_enabled():
	health_regen.regen_enabled = false
	health_regen.regen_per_second = 80.0
	health.damage(80)
	var result := health_regen.simulate_regen(100.0)
	assert_false(result.success, "Didn't regenerate.")
	assert_null(result.heal_result, "No heal result.")
	assert_eq(health.health, 20.0, "Health didn't change.")

func test_regen_pause_length():
	health_regen.regen_in__process = false
	health_regen.regen_per_second = 60.0
	health_regen.regen_pause_length = 2.0
	health.damage(60)
	assert_eq(health_regen.regen_pause_time_left, 2.0, "Regen is paused for 2 seconds.")
	health_regen.simulate_regen(1.5)
	assert_eq(health.health, 40.0, "Health didn't change.")
	assert_eq(health_regen.regen_pause_time_left, 0.5, "Regen is paused for 0.5 seconds.")
	health_regen.simulate_regen(1.0)
	assert_eq(health.health, 70.0, "Half regenerated to 70.")
	assert_eq(health_regen.regen_pause_time_left, 0.0, "Regen is not paused since 0.5 seconds.")

func test_regen_pause_when_damaged():
	health_regen.regen_in__process = false
	health_regen.regen_per_second = 40.0
	health_regen.regen_pause_length = 100.0
	health_regen.regen_pause_when_damaged = false
	health.damage(40)
	assert_eq(health_regen.regen_pause_time_left, 0.0, "Regen is not paused.")
	health_regen.simulate_regen(1.0)
	assert_eq(health.health, health.max_health, "Fully regenerated.")

func test_health_goes_null():
	health_regen.regen_per_second = 10.0
	var disposable_health = Health.new()
	health_regen.health = disposable_health
	disposable_health.free()
	assert_false(is_instance_valid(disposable_health), 'Health is "previously freed".')
	var result := health_regen.simulate_regen(1.0)
	assert_false(result.success, "Failed, health is freed.")
	assert_null(result.heal_result, "No healing occurred.")

func test_set_health():
	var health_2 := Health.new()
	add_child_autofree(health_2)
	health_regen.regen_pause_length = 2.0
	
	health_regen.health = health
	health.damage(10.0)
	assert_eq(health_regen.regen_pause_time_left, 2.0)
	
	health_regen.regen_pause_time_left = 0.0
	health_regen.health = health_2
	health.damage(10.0)
	assert_eq(health_regen.regen_pause_time_left, 0.0, "Old health no longer pauses regen.")
	health_2.damage(10.0)
	assert_eq(health_regen.regen_pause_time_left, 2.0, "New health pauses regen.")

func test_regen_when_dead():
	health_regen.regen_in__process = false
	health_regen.regen_per_second = 50.0
	health.kill(Health.SET_HEALTH_0)
	
	var result := health_regen.simulate_regen(1.0)
	assert_false(result.success, "Does not regen while dead by default.")
	assert_null(result.heal_result, "No heal result when dead.")
	assert_eq(health.health, 0.0)
	
	health_regen.regen_when_dead = true
	result = health_regen.simulate_regen(1.0)
	assert_true(result.success, "Regens when regen_when_dead is enabled.")
	assert_eq(result.heal_result.healed_health, 50.0)
	assert_eq(health.health, 50.0)
#endregion tests
