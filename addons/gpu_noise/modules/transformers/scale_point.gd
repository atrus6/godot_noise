@tool
extends "res://addons/gpu_noise/core/noise_module.gd"
class_name ScalePointTransformer
## Scale point transformer module.
##
## Scales the input coordinates by specified factors before
## passing them to the source module.
##
## This effectively changes the frequency/zoom of the noise pattern:
## - Scale > 1.0: Zooms in (higher frequency)
## - Scale < 1.0: Zooms out (lower frequency)
## - Scale = 1.0: No change

## X-axis scaling factor
@export var x_scale: float = 1.0

## Y-axis scaling factor
@export var y_scale: float = 1.0

## Z-axis scaling factor
@export var z_scale: float = 1.0

func _init() -> void:
	module_type = ModuleType.SCALE_POINT
	source_modules.resize(1)

func get_source_module_count() -> int:
	return 1

func get_value(x: float, y: float, z: float) -> float:
	if not source_modules[0]:
		push_error("ScalePointTransformer: Source module not set")
		return 0.0

	return source_modules[0].get_value(x * x_scale, y * y_scale, z * z_scale)
