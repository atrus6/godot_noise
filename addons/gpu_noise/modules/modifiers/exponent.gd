@tool
extends "res://addons/gpu_noise/core/noise_module.gd"
class_name ExponentModifier
## Exponent modifier module.
##
## Applies an exponent to the output value from its source module.
## The input value is first mapped from [-1, 1] to [0, 1], then
## raised to the specified exponent, and finally mapped back to [-1, 1].
##
## This can be used to emphasize or de-emphasize certain value ranges,
## effectively creating contrast or smoothing effects.

## The exponent to apply (must be positive)
@export var exponent: float = 1.0:
	set(value):
		exponent = max(0.001, value)  # Prevent zero or negative exponents

func _init() -> void:
	module_type = ModuleType.EXPONENT
	source_modules.resize(1)

func get_source_module_count() -> int:
	return 1

func get_value(x: float, y: float, z: float) -> float:
	if not source_modules[0]:
		push_error("ExponentModifier: Source module not set")
		return 0.0

	var value: float = source_modules[0].get_value(x, y, z)

	# Map from [-1, 1] to [0, 1]
	value = (value + 1.0) * 0.5

	# Apply exponent
	value = pow(abs(value), exponent)

	# Map back to [-1, 1]
	return (value * 2.0) - 1.0
