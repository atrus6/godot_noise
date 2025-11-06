@tool
extends "res://addons/gpu_noise/core/noise_module.gd"
class_name BlendSelector
## Blend selector module.
##
## Blends between two source modules using a control module.
## The control module's output value determines the blend weight:
## - When control = -1.0, output = Source0
## - When control = +1.0, output = Source1
## - Values in between linearly interpolate
##
## This is useful for smoothly transitioning between two noise patterns.

func _init() -> void:
	module_type = ModuleType.BLEND
	source_modules.resize(3)  # [0] = source 0, [1] = source 1, [2] = control

func get_source_module_count() -> int:
	return 3

## Set the control module
func set_control_module(module: NoiseModule) -> void:
	source_modules[2] = module

## Get the control module
func get_control_module() -> NoiseModule:
	return source_modules[2]

func get_value(x: float, y: float, z: float) -> float:
	if not source_modules[0] or not source_modules[1] or not source_modules[2]:
		push_error("BlendSelector: All source modules (source0, source1, control) must be set")
		return 0.0

	var value0: float = source_modules[0].get_value(x, y, z)
	var value1: float = source_modules[1].get_value(x, y, z)
	var control: float = source_modules[2].get_value(x, y, z)

	# Map control value from [-1, 1] to [0, 1]
	var alpha: float = (control + 1.0) * 0.5
	alpha = clampf(alpha, 0.0, 1.0)

	# Linearly interpolate between the two values
	return NoiseUtils.lerp(value0, value1, alpha)
