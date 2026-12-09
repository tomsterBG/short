extends GutTest


#region variables
var poly: ThickArcPoly2D
#endregion variables


#region virtual
func before_each():
	poly = ThickArcPoly2D.new()
	add_child_autofree(poly)
#endregion virtual


#region tests
func test_initial_values():
	assert_eq(poly.from_angle, 0.0)
	assert_almost_eq(poly.to_angle, PI / 2.0, GConst.ERROR_INTERVAL)
	assert_eq(poly.outer_radius, 40.0)
	assert_eq(poly.inner_radius, 20.0)
	assert_null(poly.radius_curve)
	assert_eq(poly.vertices, 6)
	assert_eq(poly.offset_position, Vector2.ZERO)

func test_value_clamping():
	poly.outer_radius = -10.0
	assert_eq(poly.outer_radius, 0.0)
	poly.inner_radius = -10.0
	assert_eq(poly.inner_radius, 0.0)
	poly.vertices = 0
	assert_eq(poly.vertices, 2, "Arc requires at least 2 vertices.")
	assert_eq(poly._generate_poly().size(), 4, "Generates valid polygon without crashing.")
#endregion tests
