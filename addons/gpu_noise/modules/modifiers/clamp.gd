@tool
extends "res://addons/gpu_noise/core/noise_module.gd"
class_name ClampModifier
## Clamp modifier module.
##
## Clamps the output value from its source module to a specified range.
## Values below the minimum are set to the minimum, and values above
## the maximum are set to the maximum.
##
## Useful for limiting noise ranges or creating plateaus.

## Lower bound of the clamping range
@export var lower_bound: float = -1.0

## Upper bound of the clamping range
@export var upper_bound: float = 1.0

func _init() -> void:
	module_type = ModuleType.CLAMP
	source_modules.resize(1)

func get_source_module_count() -> int:
	return 1

func get_value(x: float, y: float, z: float) -> float:
	if not source_modules[0]:
		push_error("ClampModifier: Source module not set")
		return 0.0

	var value: float = source_modules[0].get_value(x, y, z)
	return clampf(value, lower_bound, upper_bound)
