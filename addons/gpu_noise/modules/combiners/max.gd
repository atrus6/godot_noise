@tool
extends "res://addons/gpu_noise/core/noise_module.gd"
class_name MaxCombiner
## Max combiner module.
##
## Outputs the maximum of the two source modules.
## Result = max(Source0, Source1)
##
## Useful for creating unions of patterns or selecting
## the higher of two noise values.

func _init() -> void:
	module_type = ModuleType.MAX
	source_modules.resize(2)

func get_source_module_count() -> int:
	return 2

func get_value(x: float, y: float, z: float) -> float:
	if not source_modules[0] or not source_modules[1]:
		push_error("MaxCombiner: Both source modules must be set")
		return 0.0

	var value0: float = source_modules[0].get_value(x, y, z)
	var value1: float = source_modules[1].get_value(x, y, z)

	return max(value0, value1)
