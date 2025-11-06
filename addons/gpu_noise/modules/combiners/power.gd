@tool
extends "res://addons/gpu_noise/core/noise_module.gd"
class_name PowerCombiner
## Power combiner module.
##
## Raises the value from source module 0 to the power of the value
## from source module 1.
## Result = Source0 ^ Source1
##
## Both values are first mapped to positive range [0, 1] before
## the operation, then mapped back to [-1, 1].

func _init() -> void:
	module_type = ModuleType.POWER
	source_modules.resize(2)

func get_source_module_count() -> int:
	return 2

func get_value(x: float, y: float, z: float) -> float:
	if not source_modules[0] or not source_modules[1]:
		push_error("PowerCombiner: Both source modules must be set")
		return 0.0

	var value0: float = source_modules[0].get_value(x, y, z)
	var value1: float = source_modules[1].get_value(x, y, z)

	# Map from [-1, 1] to [0, 1]
	value0 = (value0 + 1.0) * 0.5
	value1 = (value1 + 1.0) * 0.5

	# Apply power operation
	var result: float = pow(value0, value1)

	# Map back to [-1, 1]
	return (result * 2.0) - 1.0
