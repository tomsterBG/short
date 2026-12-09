extends GutTest


#region constants
const ALLOW_EMPTY := true
const CASE_SENSITIVE := true
#endregion constants


#region tests
	#region getters
func test_get_class_name():
	assert_eq(StringLib.get_class_name(""), "")
	assert_eq(StringLib.get_class_name("var my_var\nclass_name StringLib"), "")
	assert_eq(StringLib.get_class_name("func my_var\nclass_name StringLib"), "")
	assert_eq(StringLib.get_class_name("class my_var\nclass_name StringLib"), "")
	assert_eq(StringLib.get_class_name("const my_var\nclass_name StringLib"), "")
	assert_eq(StringLib.get_class_name("signal my_var\nclass_name StringLib"), "")
	assert_eq(StringLib.get_class_name("#class_name StringLib extends Object"), "")
	assert_eq(StringLib.get_class_name('"class_name StringLib extends Object"'), "")
	assert_eq(StringLib.get_class_name("class_name StringLib extends Object"), "StringLib")
	assert_eq(StringLib.get_class_name("\n\t\nclass_name StringLib extends Object"), "StringLib")
	assert_eq(StringLib.get_class_name("@abstract class_name StringLib extends Object"), "StringLib")
	assert_eq(StringLib.get_class_name("\n@abstract class_name StringLib extends Object"), "StringLib")
	assert_eq(StringLib.get_class_name("\n\t@abstract class_name StringLib extends Object"), "StringLib")
	assert_eq(StringLib.get_class_name("@tool\n@icon(\"my_icon\")\n@abstract class_name StringLib extends Object"), "StringLib")

func test_get_base_class():
	assert_eq(StringLib.get_base_class(""), "")
	assert_eq(StringLib.get_base_class("extends Object"), "Object")
	assert_eq(StringLib.get_base_class("var my_var\nextends Object"), "")
	assert_eq(StringLib.get_base_class("func my_var\nextends Object"), "")
	assert_eq(StringLib.get_base_class("class my_var\nextends Object"), "")
	assert_eq(StringLib.get_base_class("const my_var\nextends Object"), "")
	assert_eq(StringLib.get_base_class("signal my_var\nextends Object"), "")
	assert_eq(StringLib.get_base_class("#class_name StringLib extends Object"), "")
	assert_eq(StringLib.get_base_class('"class_name StringLib extends Object"'), "")
	assert_eq(StringLib.get_base_class("class_name StringLib extends Object"), "Object")
	assert_eq(StringLib.get_base_class("\n\t\nclass_name StringLib extends Object"), "Object")
	assert_eq(StringLib.get_base_class("@abstract class_name StringLib extends Object"), "Object")
	assert_eq(StringLib.get_base_class("\n@abstract class_name StringLib extends Object"), "Object")
	assert_eq(StringLib.get_base_class("\n\t@abstract class_name StringLib extends Object"), "Object")
	assert_eq(StringLib.get_base_class("@tool\n@icon(\"my_icon\")\n@abstract class_name StringLib extends Object"), "Object")

func test_get_referenced_classes():
	assert_eq(StringLib.get_referenced_classes("Convert.meter_to_cm(9.0)"), {&"Convert": 1})
	assert_eq(StringLib.get_referenced_classes("Vector2i(8, 2)"), {&"Vector2i": 1})
	assert_eq(StringLib.get_referenced_classes("var a: Node\nfunc f():\n\tConvert.meter_to_cm(9.0)"), {&"Node": 1, &"Convert": 1})

func test_get_indent_level():
	assert_eq(StringLib.get_indent_level(""), 0)
	assert_eq(StringLib.get_indent_level(" "), 0)
	assert_eq(StringLib.get_indent_level("	"), 1)
	assert_eq(StringLib.get_indent_level(" 	 	"), 0)
	assert_eq(StringLib.get_indent_level("		"), 2)
	assert_eq(StringLib.get_indent_level("	 	 	"), 1)
	assert_eq(StringLib.get_indent_level("			"), 3)

func test_get_comment():
	assert_eq(StringLib.get_comment(""), "")
	assert_eq(StringLib.get_comment("#"), "#")
	assert_eq(StringLib.get_comment("'#' My comment."), "")
	assert_eq(StringLib.get_comment('"#" My comment.'), "")
	assert_eq(StringLib.get_comment("# My comment."), "# My comment.")

func test_get_region_name():
	assert_eq(StringLib.get_region_name(""), "")
	assert_eq(StringLib.get_region_name("tags"), "")
	assert_eq(StringLib.get_region_name("# region Tags"), "")
	assert_eq(StringLib.get_region_name("# endregion WHY"), "")
	assert_eq(StringLib.get_region_name("#region tags"), "tags")
	assert_eq(StringLib.get_region_name("#region Tags"), "Tags")
	assert_eq(StringLib.get_region_name("#endregion WHY"), "WHY")

func test_get_todo_info():
	assert_eq(StringLib.get_todo_info(""), "")
	assert_eq(StringLib.get_todo_info("TODO Hello world!"), "")
	assert_eq(StringLib.get_todo_info("#TODO Hello world!"), "")
	assert_eq(StringLib.get_todo_info("# TODO Hello world!"), "Hello world!")
	assert_eq(StringLib.get_todo_info("# TODO: Hello world!"), "Hello world!")
	assert_eq(StringLib.get_todo_info(" 	 # TODO: Hello world!"), "Hello world!")
	assert_eq(StringLib.get_todo_info("func my_func(): # TODO: rename this"), "rename this")
	assert_eq(StringLib.get_todo_info(" 	 func my_func(): # TODO: rename this"), "rename this")
	assert_eq(StringLib.get_todo_info("func my_func() -> void: # TODO: rename this"), "rename this")
	assert_eq(StringLib.get_todo_info("#TODO Hello world!", ["#TODO"]), "Hello world!")

func test_get_project_relative_path():
	assert_eq(StringLib.get_project_relative_path(""), "")
	assert_eq(StringLib.get_project_relative_path(ProjectSettings.globalize_path("res://tests/files")), "res://tests/files")

func test_get_lines_in_file():
	var file_empty := "res://tests/accurate/string/empty file.txt"
	var file_79 := "res://tests/accurate/string/79 line text.md"
	var file_123 := "uid://dri8lfgb8uvm6"
	assert_eq(StringLib.get_lines_in_file(file_empty), 0, "Lines are 0.")
	assert_eq(StringLib.get_lines_in_file(file_empty, !ALLOW_EMPTY), 0, "Lines are 0.")
	assert_eq(StringLib.get_lines_in_file(file_79), 79, "Lines are 79.")
	assert_eq(StringLib.get_lines_in_file(file_79, !ALLOW_EMPTY), 1, "Only 1 non-empty line.")
	assert_eq(StringLib.get_lines_in_file(file_123), 123, "Lines are 123.")
	assert_eq(StringLib.get_lines_in_file(file_123, !ALLOW_EMPTY), 2, "Only 2 non-empty lines.")

func test_get_line_at_offset():
	assert_eq(StringLib.get_line_at_offset("", 0), 1)
	assert_eq(StringLib.get_line_at_offset("a\n", 0), 1)
	assert_eq(StringLib.get_line_at_offset("a\n", 1), 1)
	assert_eq(StringLib.get_line_at_offset("string", 999), 1)
	assert_eq(StringLib.get_line_at_offset("string\ntwo", 999), 2)
	assert_eq(StringLib.get_line_at_offset("string\n\nthree", 6), 1)
	assert_eq(StringLib.get_line_at_offset("string\n\nthree", 7), 2)
	assert_eq(StringLib.get_line_at_offset("string\n\nthree", 8), 3)
	assert_eq(StringLib.get_line_at_offset("string\n\n\n", 8), 3)
	assert_eq(StringLib.get_line_at_offset("string\n\n\n", 9), 3)

func test_get_function_name():
	assert_eq(StringLib.get_function_name(" func hello"), "hello")
	assert_eq(StringLib.get_function_name("func my_problem"), "my_problem")
	assert_eq(StringLib.get_function_name("static func  my_problem"), "my_problem")
	assert_eq(StringLib.get_function_name("static  func my_problem()"), "my_problem")
	assert_eq(StringLib.get_function_name("@abstract func my_problem"), "my_problem")
	assert_eq(StringLib.get_function_name(" @abstract  func  my_problem()"), "my_problem")
	assert_eq(StringLib.get_function_name(" @abstract  func  my_problem ()"), "my_problem")
	assert_eq(StringLib.get_function_name("static func "), "")
	assert_eq(StringLib.get_function_name("static var"), "")
	assert_eq(StringLib.get_function_name(" func "), "")
	assert_eq(StringLib.get_function_name("func"), "")
	assert_eq(StringLib.get_function_name(""), "")

func test_get_function_names():
	assert_eq(StringLib.get_function_names(FileAccess.get_file_as_string("uid://cgftb1w5yi4lr")), PackedStringArray(["get_class_name", "get_base_class", "get_referenced_classes", "get_indent_level", "get_comment", "get_region_name", "get_todo_info", "get_project_relative_path", "get_lines_in_file", "get_line_at_offset", "get_function_name", "get_function_names", "is_affirmative", "is_negative", "is_binary", "is_character", "is_digit", "is_letter", "is_func_definition", "is_var_definition", "is_signal_definition", "is_region_start", "is_region_end", "is_inside_string", "is_inside_comment", "is_valid_action", "strip_comment", "strip_strings"]))
	#endregion getters

	#region is_
func test_is_affirmative():
	assert_true(StringLib.is_affirmative("1"), "Affirmative.")
	assert_true(StringLib.is_affirmative("y"), "Affirmative.")
	assert_true(StringLib.is_affirmative("yes"), "Affirmative.")
	assert_true(StringLib.is_affirmative("true"), "Affirmative.")
	assert_true(StringLib.is_affirmative("Yes"), "Affirmative regardless of case.")
	assert_true(StringLib.is_affirmative("TRUE"), "Affirmative regardless of case.")
	
	assert_false(StringLib.is_affirmative("false"), "Not affirmative.")
	assert_false(StringLib.is_affirmative("no"), "Not affirmative.")
	assert_false(StringLib.is_affirmative("n"), "Not affirmative.")
	assert_false(StringLib.is_affirmative("0"), "Not affirmative.")
	assert_false(StringLib.is_affirmative(""), "Not affirmative.")
	
	assert_true(StringLib.is_affirmative("да", !CASE_SENSITIVE, ["да", "ok"]), "Affirmative.")
	assert_false(StringLib.is_affirmative("yes", !CASE_SENSITIVE, ["да", "ok"]), "Not affirmative.")
	assert_false(StringLib.is_affirmative("Yes", CASE_SENSITIVE), "Not affirmative, case-sensitive.")

func test_is_negative():
	assert_true(StringLib.is_negative("0"), "Negative.")
	assert_true(StringLib.is_negative("n"), "Negative.")
	assert_true(StringLib.is_negative("no"), "Negative.")
	assert_true(StringLib.is_negative("false"), "Negative.")
	assert_true(StringLib.is_negative("No"), "Negative regardless of case.")
	assert_true(StringLib.is_negative("FALSE"), "Negative regardless of case.")
	
	assert_false(StringLib.is_negative("true"), "Not negative.")
	assert_false(StringLib.is_negative("yes"), "Not negative.")
	assert_false(StringLib.is_negative("y"), "Not negative.")
	assert_false(StringLib.is_negative("1"), "Not negative.")
	assert_false(StringLib.is_negative(""), "Not negative.")
	
	assert_true(StringLib.is_negative("не", !CASE_SENSITIVE, ["не", "ew"]), "Negative.")
	assert_false(StringLib.is_negative("no", !CASE_SENSITIVE, ["не", "ew"]), "Not negative.")
	assert_false(StringLib.is_negative("No", CASE_SENSITIVE), "Not negative, case-sensitive.")

func test_is_binary():
	assert_true(StringLib.is_binary("100111011101100"), "A number in binary.")
	assert_false(StringLib.is_binary("100O1101O101100"), "Not a number in binary.")
	assert_false(StringLib.is_binary(""), "Not a number in binary.")

func test_is_character():
	assert_true(StringLib.is_character("7"), "A character.")
	assert_true(StringLib.is_character("A"), "A character.")
	assert_true(StringLib.is_character("*"), "A character.")
	assert_false(StringLib.is_character("923"), "Not a character.")
	assert_false(StringLib.is_character("chap"), "Not a character.")
	assert_false(StringLib.is_character(""), "Not a character.")

func test_is_digit():
	assert_true(StringLib.is_digit("2"), "A digit.")
	assert_false(StringLib.is_digit("69"), "Not a digit.")
	assert_false(StringLib.is_digit("a"), "Not a digit.")
	assert_false(StringLib.is_digit(""), "Not a digit.")

func test_is_letter():
	assert_true(StringLib.is_letter("t"), "A letter.")
	assert_false(StringLib.is_letter("zag"), "Not a letter.")
	assert_false(StringLib.is_letter("8"), "Not a letter.")
	assert_false(StringLib.is_letter(""), "Not a letter.")

func test_is_func_definition():
	assert_true(StringLib.is_func_definition("func"), "A function.")
	assert_true(StringLib.is_func_definition(" func "), "A function.")
	assert_true(StringLib.is_func_definition(" func hello"), "A function.")
	assert_true(StringLib.is_func_definition("static func "), "A function.")
	assert_true(StringLib.is_func_definition("func my_problem"), "A function.")
	assert_true(StringLib.is_func_definition("static func my_problem"), "A function.")
	assert_true(StringLib.is_func_definition("static  func my_problem()"), "A function.")
	assert_true(StringLib.is_func_definition("@abstract func my_problem"), "A function.")
	assert_true(StringLib.is_func_definition("@abstract static func my_problem()"), "A function.")
	assert_false(StringLib.is_func_definition("static var"), "Not a function.")
	assert_false(StringLib.is_func_definition(""), "Not a function.")
	assert_false(StringLib.is_func_definition("""# - Optimize the ordering of (line.contains("var") or line.contains("func") or line.contains("signal") or line.contains("const")) with data. Run a script that says "Definitions: var - x, func - x, signal - x, const - x\""""), "Not a function.")
	assert_false(StringLib.is_func_definition("var f = func ()"), "Lambda assignment is not a function.")

func test_is_var_definition():
	assert_true(StringLib.is_var_definition("var hello"), "A variable.")
	assert_true(StringLib.is_var_definition(" var world"), "A variable.")
	assert_true(StringLib.is_var_definition("@export var hello"), "A variable.")
	assert_true(StringLib.is_var_definition("@onready var ready"), "A variable.")
	assert_true(StringLib.is_var_definition(" 	 var weird_tabs"), "A variable.")
	assert_false(StringLib.is_var_definition(" var "), "Not a variable.")
	assert_false(StringLib.is_var_definition("var"), "Not a variable.")
	assert_false(StringLib.is_var_definition(""), "Not a variable.")

func test_is_signal_definition():
	assert_true(StringLib.is_signal_definition("signal peed"), "A signal.")
	assert_true(StringLib.is_signal_definition(" 	 signal weird_tabs"), "A signal.")
	assert_false(StringLib.is_signal_definition(" 	 signal "), "Not a signal.")
	assert_false(StringLib.is_signal_definition(" signal "), "Not a signal.")
	assert_false(StringLib.is_signal_definition("signal"), "Not a signal.")
	assert_false(StringLib.is_signal_definition(""), "Not a signal.")

func test_is_region_start():
	assert_true(StringLib.is_region_start("#region"), "A #region.")
	assert_true(StringLib.is_region_start("	#region"), "A #region.")
	assert_true(StringLib.is_region_start("#region hello"), "A #region.")
	assert_false(StringLib.is_region_start("# region"), "Not a #region.")
	assert_false(StringLib.is_region_start(""), "Not a #region.")

func test_is_region_end():
	assert_true(StringLib.is_region_end("#endregion"), "An #endregion.")
	assert_true(StringLib.is_region_end("	#endregion"), "An #endregion.")
	assert_true(StringLib.is_region_end("#endregion bye"), "An #endregion.")
	assert_false(StringLib.is_region_end("# endregion"), "Not an #endregion.")
	assert_false(StringLib.is_region_end(""), "Not an #endregion.")

func test_is_inside_string():
	assert_eq('var my := "Stringy" '[9], ' ', "Space.")
	assert_false(StringLib.is_inside_string('var my := "Stringy" ', 9), "Not inside a string.")
	assert_eq('var my := "Stringy" '[10], '"', "Double quotes.")
	assert_true(StringLib.is_inside_string('var my := "Stringy" ', 10), "Inside a string.")
	assert_eq('var my := "Stringy" '[18], '"', "Double quotes.")
	assert_true(StringLib.is_inside_string('var my := "Stringy" ', 18), "Inside a string.")
	assert_eq('var my := "Stringy" '[19], ' ', "Space.")
	assert_false(StringLib.is_inside_string('var my := "Stringy" ', 19), "Not inside a string.")
	assert_false(StringLib.is_inside_string(' ', 0), "Not inside a string.")

func test_is_inside_comment():
	assert_eq('# This is a comment.\n '[20], '\n', "New line.")
	assert_true(StringLib.is_inside_comment('# This is a comment.\n ', 20), "Inside a comment.")
	assert_eq('# This is a comment.\n '[21], ' ', "Space.")
	assert_false(StringLib.is_inside_comment('# This is a comment.\n ', 21), "Not inside a comment.")
	assert_false(StringLib.is_inside_comment('"# ', 2), "Not inside a comment.")
	assert_false(StringLib.is_inside_comment(' ', 0), "Not inside a comment.")

func test_is_valid_action():
	assert_eq(StringLib.is_valid_action("why?"), false, "Not an action.")
	assert_eq(StringLib.is_valid_action("walk_left"), true, "An action.")
	assert_eq(StringLib.is_valid_action("walk_up"), true, "An action.")
	#endregion is_

func test_strip_comment():
	assert_eq(StringLib.strip_comment("#var my_var"), "")
	assert_eq(StringLib.strip_comment("var #my_var"), "var ")
	assert_eq(StringLib.strip_comment("var my#_var"), "var my")
	assert_eq(StringLib.strip_comment("var my_var"), "var my_var")
	assert_eq(StringLib.strip_comment('var my_var = "#"'), 'var my_var = "#"')
	assert_eq(StringLib.strip_comment("var my_var = '#'"), "var my_var = '#'")

func test_strip_strings():
	assert_eq(StringLib.strip_strings("'var my_var'"), "")
	assert_eq(StringLib.strip_strings('"var my_var"'), "")
	assert_eq(StringLib.strip_strings('var "my_var"'), "var ")
	assert_eq(StringLib.strip_strings('var my"_"var'), "var myvar")
	assert_eq(StringLib.strip_strings('var my"#"var'), "var myvar")
	assert_eq(StringLib.strip_strings('var my_var = #""'), 'var my_var = #""')
	assert_eq(StringLib.strip_strings("var my_var = #''"), "var my_var = #''")
#endregion tests
