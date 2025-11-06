@tool
extends "res://addons/gpu_noise/core/noise_module.gd"
class_name AbsModifier
## Absolute value modifier module.
##
## Outputs the absolute value of the input from its source module.
## This creates a "folded" effect where negative values become positive.
##
## Useful for creating sharp ridges or emphasizing peaks and valleys.

func _init() -> void:
	module_type = ModuleType.ABS
	source_modules.resize(1)

func get_source_module_count() -> int:
	return 1

func get_value(x: float, y: float, z: float) -> float:
	if not source_modules[0]:
		push_error("AbsModifier: Source module not set")
		return 0.0

	return abs(source_modules[0].get_value(x, y, z))
