# NOTE:
# TODO:
# - Test them all!!!
# - remove_duplicates(array: Array) - removes duplicate array values
# IDEAS:
# - split_worthy(array: Array, is_worthy: Callable) -> Array[Array]: [ [worthy], [unworthy] ]
# - flatten(array: Array) - converts nested arrays to elements of the parent array
# 	- a matrixify(array, size) counterpart to turn a flat array into a matrix or something complex

## @experimental: This class could change.
## Work with arrays.
##
## Available in all scripts without any setup.
##[br][br]A collection of utilities for list transformation, deep searching, and node-list synchronization.

@abstract class_name ArrayLib extends Object


#region enums
## Defines how duplicates are handled during an intersection. See [method intersect].
enum IntersectMode {
	## Standard intersection. Result contains all duplicates found in a A and B.
	##[br][br]Examples:
	##[br][code][1, 1, 1][/code] intersected with [code][1, 1][/code] results in [code][1, 1][/code].
	##[br][code][1, 1][/code] intersected with [code][1, 1, 1][/code] results in [code][1, 1][/code].
	STANDARD,
	## Filter mode. Result contains every element from A that exists in B.
	##[br][br]Examples:
	##[br][code][1, 1, 1][/code] intersected with [code][1, 1][/code] results in [code][1, 1, 1][/code].
	##[br][code][1, 1][/code] intersected with [code][1, 1, 1][/code] results in [code][1, 1][/code].
	B_IS_FILTER,
}

## Defines how duplicates are handled during an exclusion. See [method exclude].
enum ExcludeMode {
	## Standard exclusion. Result excludes all duplicates found in A and B.
	##[br][br]Examples:
	##[br][code][1, 1, 1][/code] excluded with [code][1, 1][/code] results in [code][1][/code].
	##[br][code][1, 1][/code] excluded with [code][1, 1, 1][/code] results in [code][1][/code].
	STANDARD,
	## Filter mode. Result contains every element from A that doesn't exist in B.
	##[br][br]Examples:
	##[br][code][1, 1, 1][/code] excluded with [code][1, 1][/code] results in [code][][/code].
	##[br][code][1, 1][/code] excluded with [code][1, 1, 1][/code] results in [code][][/code].
	B_IS_FILTER,
}
#endregion enums


#region getters
## Returns an [Array] of values extracted from the [param property_path] of each [Object] in [param objects].
##[br][br]Fills each failed object with [code]null[/code], this way input indices correspond to output indices.
static func get_objects_property(objects: Array[Object], property_path: NodePath) -> Array:
	var result := []
	
	for object in objects:
		if object:
			result.append(object.get_indexed(property_path))
		else:
			result.append(null)
	
	return result

## Returns an [Array] of values extracted from the [param property_paths] of the [param object].
##[br][br]Fills each failed path or invalid [param object] with [code]null[/code], this way input indices correspond to output indices.
##[br][br][param property_paths] is an [Array] of [NodePath], [String], or [StringName].
static func get_object_properties(object: Object, property_paths: Array) -> Array:
	var result: Array = []
	
	for property_path: Variant in property_paths:
		if object and (property_path is NodePath or property_path is String or property_path is StringName):
			result.append(object.get_indexed(NodePath(property_path)))
		else:
			result.append(null)
	
	return result

## Returns the sum of all [member WeightedValue.weight] values in [param weighted_array].
static func get_total_weight(weighted_array: Array[WeightedValue]) -> float:
	var total_weight: float = 0.0
	for weighted_value: WeightedValue in weighted_array:
		total_weight += weighted_value.weight
	return total_weight

## Returns the element at [param index], wrapping around if the index is out of bounds.
static func get_wrapped(array: Array, index: int) -> Variant:
	if array.is_empty():
		return null
	return array[posmod(index, array.size())]
#endregion getters


#region methods
## Returns a [Dictionary] where keys are the values of [param property] of each [Object], and values are arrays of [Object]s sharing that property value.
static func group_by_property(objects: Array[Object], property: StringName) -> Dictionary:
	var result := {}
	
	for object in objects:
		var key: Variant = object.get(property) if object and property in object else null
		if !result.has(key):
			result[key] = []
		result[key].append(object)
	
	return result

# TODO: Add settings to flip which is key and value.
## Returns a dictionary where keys are the values of [param property], and values are the items themselves.
##[br][br][note]If multiple items share the same property value, the last one wins.[/note]
static func index_by_property(objects: Array[Object], property: StringName) -> Dictionary:
	var result := {}
	
	for object in objects:
		if object and property in object:
			result[object.get(property)] = object
	
	return result

## Returns a new array with all [code]null[/code] or previously freed objects removed.
static func cleanup(array: Array) -> Array:
	return array.filter(
		func(item: Variant) -> bool:
			if typeof(item) == TYPE_OBJECT:
				if !is_instance_valid(item): return false
				return !(item is Node and item.is_queued_for_deletion())
			return item != null
	)

## Returns a new flat array containing elements from nested arrays up to the specified [param depth].
##[br][br][note]A [param depth] of [code]1[/code] flattens exactly one level of nesting.
##[br][br]Example with depth 1: [code][1, [2, [3]]][/code] becomes [code][1, 2, [3]][/code].[/note]
static func flatten(array: Array, depth := 999) -> Array:
	var result: Array = []
	
	for item: Variant in array:
		if depth > 0 and typeof(item) == TYPE_ARRAY:
			result.append_array(flatten(item, depth - 1))
		else:
			result.append(item)
	
	return result

## Returns an array of items that are in both [param array_a] and [param array_b].
##[br][br]By default, [enum IntersectMode] is [code]STANDARD[/code].
##[br]Use [code]IntersectMode.B_IS_FILTER[/code] to treat this as a filter where all copies in A are included if the item exists in B.
static func intersect(array_a: Array, array_b: Array, mode := IntersectMode.STANDARD) -> Array:
	if mode == IntersectMode.B_IS_FILTER:
		return array_a.filter(func(item: Variant) -> bool: return array_b.has(item))
	
	var result: Array = []
	var temp_b: Array = array_b.duplicate()
	for item: Variant in array_a:
		var index: int = temp_b.find(item)
		if index != -1:
			result.append(item)
			temp_b.remove_at(index)
	return result

## Returns an array of items that are in [param array_a] but NOT in [param array_b].
##[br][br]By default, [enum ExcludeMode] is [code]STANDARD[/code].
##[br]Use [code]ExcludeMode.B_IS_FILTER[/code] to treat this as a filter where all copies in A are excluded if the item exists in B.
static func exclude(array_a: Array, array_b: Array, mode := ExcludeMode.STANDARD) -> Array:
	if mode == ExcludeMode.B_IS_FILTER:
		return array_a.filter(func(item: Variant) -> bool: return !array_b.has(item))
	
	var result: Array = []
	var temp_b: Array = array_b.duplicate()
	for item: Variant in array_a:
		var index: int = temp_b.find(item)
		if index == -1:
			result.append(item)
		else:
			temp_b.remove_at(index)
	return result

## Returns an array combining both arrays, except duplicates.
##[br][br][note]Use [method Array.append_array] if you just want to merge two arrays.[/note]
static func merge(array_a: Array, array_b: Array) -> Array:
	var result: Array = array_a.duplicate()
	
	for item: Variant in array_b:
		if !result.has(item):
			result.append(item)
	
	return result

## Returns [code]true[/code] if every element in [param small_array] exists in [param large_array].
##[br][br][note]Use [method Array.all] for similar uses.[/note]
static func contains_all(large_array: Array, small_array: Array) -> bool:
	return small_array.all(
		func(item: Variant) -> bool:
			return large_array.has(item)
	)

# IDEAS: Simplify by using NodePath and dropping call support.
## Searches through [param context.objects] for the first [Object] for which [param context.condition] returns true. See [ArrayLib.FindObjectContext] for more info.
##[br][br]If [param context.object_children] isn't an empty [StringName], this function becomes recursive and searches each object's children too. Supports dot syntax and methods. See [ArrayLib.FindObjectContext] for more info.
static func find_object(context: FindObjectContext) -> Object:
	for object in context.objects:
		if context.condition.call(object):
			return object
		
		var children: Array = context.get_children(object)
		if children.is_empty(): continue
		
		var child_objects: Array[Object] = []
		child_objects.assign(children)
		var result: Object = find_object(FindObjectContext.new(child_objects, context.condition, context.object_children))
		if result:
			return result
	
	return null

## Searches through [param context.objects] for all [Object]s for which [param context.condition] returns true. See [ArrayLib.FindObjectContext] for more info.
##[br][br]If [param context.object_children] isn't an empty [StringName], this function becomes recursive and searches each object's children too. Supports dot syntax and methods. See [ArrayLib.FindObjectContext] for more info.
static func find_objects(context: FindObjectContext) -> Array[Object]:
	var results: Array[Object] = []
	
	for object in context.objects:
		if context.condition.call(object):
			results.append(object)
		
		var children: Array = context.get_children(object)
		if children.is_empty(): continue
		
		var child_objects: Array[Object] = []
		child_objects.assign(children)
		results.append_array(find_objects(FindObjectContext.new(child_objects, context.condition, context.object_children)))
	
	return results

## Returns the sum of the given [param property] across every [Object] in [param objects].
static func sum_property(objects: Array[Object], property: StringName) -> float:
	var total: float = 0.0
	
	for object in objects:
		if object and property in object:
			total += float(object.get(property))
	
	return total

## Returns the average of the given [param property] across all [Object]s in [param objects].
static func average_property(objects: Array[Object], property: StringName) -> float:
	if objects.is_empty():
		return 0.0
	
	return sum_property(objects, property) / objects.size()

## Picks a random element from [param weighted_array] according to its [member WeightedValue.weight]. Returns [code]null[/code] if [param weighted_array] is empty or all weights are [code]0.0[/code].
##[br]You can set [param random_number] to a value between [code]0.0[/code] and [method get_total_weight] (inclusive) to control the outcome, where [code]0.0[/code] represents the first element in [param weighted_array] and [method get_total_weight] represents the last, and any value in-between corresponds to the weights of each element. This is useful for getting deterministic results.
##[br][br][note]See also [method Array.pick_random] when you don't need weights.[/note]
##[br][br][note]Useful for music playlists, loot drops, procedural generation and more.[/note]
static func pick_random(weighted_array: Array[WeightedValue], random_number := randf_range(0.0, get_total_weight(weighted_array))) -> WeightedValue:
	assert(random_number >= 0.0 and random_number <= get_total_weight(weighted_array), "Random number must be between 0 and total_weight (inclusive).")
	var current_weight := 0.0
	
	for weighted_value in weighted_array:
		if weighted_value.weight <= 0.0: continue
		current_weight += weighted_value.weight
		if random_number <= current_weight:
			return weighted_value
	return null

## Safely moves an item from [param from_index] to [param to_index], shifting others.
static func move(array: Array, from_index: int, to_index: int) -> void:
	var size := array.size()
	if size < 2: return
	
	from_index = clampi(from_index, 0, size - 1)
	to_index = clampi(to_index, 0, size - 1)
	if from_index == to_index: return
	
	var item: Variant = array.pop_at(from_index)
	array.insert(to_index, item)

## Swaps the positions of two items at the given indices.
##[br][br][note]Does nothing if [param index_a] or [param index_b] is invalid.[/note]
static func swap(array: Array, index_a: int, index_b: int) -> void:
	var size := array.size()
	if index_a < 0 or index_a >= size or index_b < 0 or index_b >= size:
		return
	# NOTE: Could use XOR swap, but elements may be incompatible with it, idk. Must test first.
	var temp: Variant = array[index_a]
	array[index_a] = array[index_b]
	array[index_b] = temp

# TODO: Add a way to know if the order of a new element is different, without the influence of added/removed elements.
## Compares two arrays and returns an [ArrayLib.DiffResult].
static func diff(old_array: Array, new_array: Array) -> DiffResult:
	var result := DiffResult.new()
	
	for item: Variant in new_array:
		if !old_array.has(item):
			result.added.append(item)
		else:
			result.kept.append(item)
	
	for item: Variant in old_array:
		if !new_array.has(item):
			result.removed.append(item)
	
	return result

## Synchronizes children nodes of [member ArrayLib.SyncContext.parent_node] to match the state of [member ArrayLib.SyncContext.data_array].
##[br][br][note][member ArrayLib.SyncContext.factory] must be a [Callable] that takes a data item and returns a new [Node].[/note]
##[br][br][note]This method uses metadata [member ArrayLib.SyncContext.metadata_name] to track node ownership.[/note]
static func sync_nodes(context: SyncContext) -> void:
	var data_to_node_map: Dictionary = {}
	
	# NOTE: Populate data_to_node_map.
	# BUG: What if multiple nodes have the same value for metadata_name? Overwrite?
	for child in context.parent_node.get_children():
		if child.has_meta(context.metadata_name):
			data_to_node_map[child.get_meta(context.metadata_name)] = child
	
	for i in context.data_array.size():
		var data: Variant = context.data_array[i]
		var node: Node
		
		# NOTE: Find existing node.
		if data_to_node_map.has(data):
			node = data_to_node_map[data]
			data_to_node_map.erase(data)
		else: # NOTE: Create new node.
			node = context.factory.call(data)
			assert(node, "Factory failed to create node.")
			node.set_meta(context.metadata_name, data)
			context.parent_node.add_child(node)
		
		if context.sync_position: # NOTE: Sync the position.
			context.parent_node.move_child(node, i)
	
	# NOTE: Erase nodes with unfound data.
	for data: Variant in data_to_node_map:
		var orphaned_node: Node = data_to_node_map[data]
		orphaned_node.queue_free()

## Constructs an array from a CSV line.
static func from_csv(line: String) -> PackedStringArray:
	return line.split(",")
#endregion methods


#region classes
## Result of an array comparison.
class DiffResult:
	## Items added in the new array.
	var added: Array = []
	## Items removed from the old array.
	var removed: Array = []
	## Items present in both arrays. May have a different order.
	var kept: Array = []

## Context for [method ArrayLib.find_object] and [method ArrayLib.find_objects].
class FindObjectContext:
	## Array of [Objects] to search in.
	var objects: Array[Object]
	## A [bool] function which is called with each [Object] as a parameter. If it returns [code]true[/code], the [Object] will be included in the result.
	var condition: Callable
	## The property or method where children of an object can be found. Used for recursive search. No recursion if this is empty ([code]&""[/code]).
	##[br][br]If a property ends in [code]()[/code], it will be called like a method, otherwise accessed like a property.
	##[br][br]Supports nested access with dot syntax.
	##[br]For example: [code]&"children.array"[/code] will go to [Object][code].children.array[/code] to get the children. 
	##[br]Method example: [code]&"my_children().array"[/code] will go to [Object][code].my_children().array[/code] to get the children. These methods must have no parameters.
	var object_children := &""
	
	
	func _init(p_objects: Array[Object], p_condition: Callable, p_object_children := &"") -> void:
		objects = p_objects
		condition = p_condition
		object_children = p_object_children
	
	
	## Returns the children of [param object] resolved via [member object_children].
	func get_children(object: Object) -> Array:
		if object_children.is_empty() or !object:
			return []
		
		var properties := object_children.split(".", !StringLib.ALLOW_EMPTY)
		var current: Variant = object
		for property: String in properties:
			if typeof(current) != TYPE_OBJECT or !is_instance_valid(current):
				return []
			if property.ends_with("()"):
				var method_name := property.trim_suffix("()")
				if current.has_method(method_name):
					current = current.call(method_name)
				else:
					return []
			elif property in current:
				current = current.get(property)
			else:
				return []
		
		return current if typeof(current) == TYPE_ARRAY else []

## Context for [method ArrayLib.sync_nodes].
class SyncContext:
	## Data corresponding to each node.
	var data_array: Array
	## Node that hosts children which correspond to [member data_array].
	var parent_node: Node
	## Method that creates a new child [Node] for a given data in [member data_array].
	var factory: Callable
	## Name of the metadata used to track which child [Node] corresponds to which data.
	var metadata_name: StringName
	## If true, sync the position of nodes in list.
	var sync_position := true
	
	
	func _init(p_data_array: Array, p_parent_node: Node, p_factory: Callable, p_metadata_name: StringName, p_sync_position := true) -> void:
		data_array = p_data_array
		parent_node = p_parent_node
		factory = p_factory
		metadata_name = p_metadata_name
		sync_position = p_sync_position

## A [member value] with a [member weight]. Used for [method ArrayLib.pick_random].
class WeightedValue:
	## The value to weight.
	var value: Variant
	## The weight. Must be non-negative and finite.
	var weight: float = 0.0: set = set_weight
	
	
	func _init(p_value: Variant, p_weight: float) -> void:
		value = p_value
		weight = p_weight
	
	
	func set_weight(p_value: float) -> void:
		assert(p_value >= 0.0 and is_finite(p_value), "Weight must be non-negative and finite.")
		weight = p_value
#endregion classes
