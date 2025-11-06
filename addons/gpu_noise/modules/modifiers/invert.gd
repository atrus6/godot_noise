@tool
extends "res://addons/gpu_noise/core/noise_module.gd"
class_name InvertModifier
## Invert modifier module.
##
## Inverts (negates) the output value from its source module.
## Positive values become negative and vice versa.
##
## Useful for flipping heightmaps, reversing gradients, or creating
## complementary patterns.

func _init() -> void:
	module_type = ModuleType.INVERT
	source_modules.resize(1)

func get_source_module_count() -> int:
	return 1

func get_value(x: float, y: float, z: float) -> float:
	if not source_modules[0]:
		push_error("InvertModifier: Source module not set")
		return 0.0

	return -source_modules[0].get_value(x, y, z)
