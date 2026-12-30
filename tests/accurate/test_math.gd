extends GutTest


#region tests
func test_constants():
	assert_almost_eq(Math.PHI, 1.618_033, GConst.ERROR_INTERVAL)

func test_get_projected_vector():
	assert_eq(Math.get_projected_vector(Vector2(3, 0), Vector2(3, 0)), Vector2(3, 0), "No change.")
	assert_eq(Math.get_projected_vector(Vector3(3, 2, 0), Vector3(3, 0, 0)), Vector3(3, 0, 0), "Flatten.")
	assert_eq(Math.get_projected_vector(Vector2(0, 3), Vector2(3, 0)), Vector2(0, 0), "Perpendicular.")
	assert_eq(Math.get_projected_vector(Vector3(-4, 2, 0), Vector3(3, 0, 0)), Vector3(-4, 0, 0), "Reverse.")

func test_remap_clamped():
	assert_eq(Math.remap_clamped(-1.0, 0.0, 100.0, 0.0, 1.0), 0.0)
	assert_eq(Math.remap_clamped(111.0, 0.0, 100.0, 0.0, 1.0), 1.0)
	assert_eq(Math.remap_clamped(3.0, 1.0, 5.0, -1.0, -5.0), -3.0)

func test_fibonacci():
	assert_eq(Math.fibonacci(0), 0)
	assert_eq(Math.fibonacci(1), 1)
	assert_eq(Math.fibonacci(2), 1)
	assert_eq(Math.fibonacci(3), 2)
	assert_eq(Math.fibonacci(4), 3)
	assert_eq(Math.fibonacci(5), 5)
	assert_eq(Math.fibonacci(40), 102_334_155)

func test_factorial():
	assert_eq(Math.factorial(0), 1)
	assert_eq(Math.factorial(1), 1)
	assert_eq(Math.factorial(2), 2)
	assert_eq(Math.factorial(3), 6)
	assert_eq(Math.factorial(4), 24)
	assert_eq(Math.factorial(5), 120)
	assert_eq(Math.factorial(12), 479_001_600)

func test_pascal_triangle():
	assert_eq(Math.pascal_triangle(0, 0), 1)
	assert_eq(Math.pascal_triangle(0, 1), 1)
	assert_eq(Math.pascal_triangle(1, 1), 1)
	assert_eq(Math.pascal_triangle(0, 2), 1)
	assert_eq(Math.pascal_triangle(1, 2), 2)
	assert_eq(Math.pascal_triangle(2, 2), 1)
	assert_eq(Math.pascal_triangle(2, 4), 6)
	assert_eq(Math.pascal_triangle(15, 30), 155_117_520)

func test_dampf():
	assert_eq(Math.dampf(1.0, 5.0, 10.0, 0.0), 1.0, "delta == 0 returns from.")
	assert_eq(Math.dampf(1.0, 5.0, 10.0, -0.5), 1.0, "Negative delta returns from.")
	assert_eq(Math.dampf(1.0, 5.0, 0.0, 0.1), 5.0, "speed <= 0 snaps to to.")
	assert_eq(Math.dampf(1.0, 5.0, -2.0, 0.1), 5.0, "Negative speed snaps to to.")
	assert_eq(Math.dampf(3.0, 3.0, 10.0, 0.1), 3.0, "from == to returns value.")
	
	var expected: float = lerpf(1.0, 5.0, 1.0 - exp(-2.0 * 0.5))
	assert_almost_eq(Math.dampf(1.0, 5.0, 2.0, 0.5), expected, GConst.ERROR_INTERVAL)
	assert_almost_eq(Math.dampf(1.0, 5.0, 10.0, 10.0), 5.0, GConst.ERROR_INTERVAL, "Approaches to over large delta.")

func test_sphere():
	assert_almost_eq(Math.sphere_surface(9.0), 1017.876_020, GConst.ERROR_INTERVAL)
	assert_almost_eq(Math.sphere_volume(9.0), 3053.628_059, GConst.ERROR_INTERVAL)

func test_triangle_area():
	assert_almost_eq(Math.triangle_area_from_three_sides(5.0, 7.0, 11.090_076), 12.500_002, GConst.ERROR_INTERVAL)

func test_segment_2d():
	assert_eq(Math.distance_to_segment_2d(Vector2(1, 1), Vector2(-5, 3), Vector2(2, 3)), 2.0)
	assert_eq(Math.segment_intersects_circle(Vector2(1, 1), 2, Vector2(-5, 3), Vector2(2, 3)), false)
	assert_eq(Math.segment_intersects_circle(Vector2(1, 1), 2.1, Vector2(-5, 3), Vector2(2, 3)), true)

func test_is_vector2_within_angle():
	assert_eq(Math.is_vector2_within_angle(Vector2(10, 0), Vector2(0, 10), deg_to_rad(91.0)), true, "Vector is within angle.")
	assert_eq(Math.is_vector2_within_angle(Vector2(10, 0), Vector2(0, 10), deg_to_rad(89.0)), false, "Vector isn't within angle.")
	assert_eq(Math.is_vector2_within_angle(Vector2(10, 10), Vector2(0, 10), deg_to_rad(46.0)), true, "Vector is within angle.")
	assert_eq(Math.is_vector2_within_angle(Vector2(10, 10), Vector2(0, 10), deg_to_rad(44.0)), false, "Vector isn't within angle.")

func test_best_directional_index():
	var candidates: Array[Vector2] = []
	assert_eq(Math.best_directional_index(Vector2(0, 0), Vector2(1, 1), candidates), -1)
	candidates = [Vector2.UP, Vector2.DOWN, Vector2.LEFT, Vector2.RIGHT]
	assert_eq(Math.best_directional_index(Vector2(0, 0), Vector2(1, 1), candidates), 1)
	assert_eq(Math.best_directional_index(Vector2(0, 0), Vector2(1, 1), candidates, 2.0), -1)
	candidates.append(Vector2(0.5, 1))
	assert_eq(Math.best_directional_index(Vector2(0, 0), Vector2(1, 1), candidates), 4)

func test_flatten_basis():
	var yawed := Basis(Vector3.UP, -PI / 2.0)
	var flat_yawed: Basis = Math.flatten_basis(yawed)
	assert_true(flat_yawed.x.is_equal_approx(Vector3.BACK))
	assert_true(flat_yawed.y.is_equal_approx(Vector3.UP))
	assert_true(flat_yawed.z.is_equal_approx(Vector3.LEFT))
	
	var pitched_down := Basis(Vector3.RIGHT, -PI / 2.0)
	var flat_pitched: Basis = Math.flatten_basis(pitched_down)
	assert_true(flat_pitched.x.is_equal_approx(Vector3.RIGHT))
	assert_true(flat_pitched.y.is_equal_approx(Vector3.UP))
	assert_true(flat_pitched.z.is_equal_approx(Vector3.BACK))
	
	var custom_flat: Basis = Math.flatten_basis(Basis.IDENTITY, Vector3.RIGHT)
	assert_true(custom_flat.y.is_equal_approx(Vector3.RIGHT))
	assert_true(custom_flat.z.is_equal_approx(Vector3.BACK))
#endregion tests
