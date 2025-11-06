@tool
extends "res://addons/gpu_noise/core/noise_module.gd"
class_name ScaleBiasModifier
## Scale and bias modifier module.
##
## Applies a scaling and bias (offset) to the output value from its source module.
## The formula is: output = (input * scale) + bias
##
## This is useful for adjusting the range and offset of noise values.
## For example, to map [-1, 1] to [0, 1], use scale=0.5 and bias=0.5.

## Scaling factor to multiply the source value
@export var scale: float = 1.0

## Bias (offset) to add to the scaled source value
@export var bias: float = 0.0

func _init() -> void:
	module_type = ModuleType.SCALE_BIAS
	source_modules.resize(1)

func get_source_module_count() -> int:
	return 1

func get_value(x: float, y: float, z: float) -> float:
	if not source_modules[0]:
		push_error("ScaleBiasModifier: Source module not set")
		return 0.0

	return source_modules[0].get_value(x, y, z) * scale + bias
