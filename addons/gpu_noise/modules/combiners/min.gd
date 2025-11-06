@tool
extends "res://addons/gpu_noise/core/noise_module.gd"
class_name MinCombiner
## Min combiner module.
##
## Outputs the minimum of the two source modules.
## Result = min(Source0, Source1)
##
## Useful for creating intersections of patterns or selecting
## the lower of two noise values.

func _init() -> void:
	module_type = ModuleType.MIN
	source_modules.resize(2)

func get_source_module_count() -> int:
	return 2

func get_value(x: float, y: float, z: float) -> float:
	if not source_modules[0] or not source_modules[1]:
		push_error("MinCombiner: Both source modules must be set")
		return 0.0

	var value0: float = source_modules[0].get_value(x, y, z)
	var value1: float = source_modules[1].get_value(x, y, z)

	return min(value0, value1)
