@tool
extends "res://addons/gpu_noise/core/noise_module.gd"
class_name AddCombiner
## Add combiner module.
##
## Outputs the sum of the two source modules.
## Result = Source0 + Source1
##
## Useful for layering different noise patterns together,
## or adding detail to existing noise.

func _init() -> void:
	module_type = ModuleType.ADD
	source_modules.resize(2)

func get_source_module_count() -> int:
	return 2

func get_value(x: float, y: float, z: float) -> float:
	if not source_modules[0] or not source_modules[1]:
		push_error("AddCombiner: Both source modules must be set")
		return 0.0

	return source_modules[0].get_value(x, y, z) + source_modules[1].get_value(x, y, z)
