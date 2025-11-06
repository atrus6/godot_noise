@tool
extends "res://addons/gpu_noise/core/noise_module.gd"
class_name SelectSelector
## Select selector module.
##
## Selects between two source modules based on a control module's output.
## When the control module's value is between the lower and upper bounds,
## it outputs from Source1, otherwise from Source0.
##
## The edge_falloff parameter controls the smoothness of the transition:
## - If falloff = 0, transition is sharp (hard selection)
## - If falloff > 0, transition is smooth over that range
##
## This is useful for creating biomes, blending terrain types, or
## applying effects conditionally.

## Lower threshold for selection
@export var lower_bound: float = -0.5

## Upper threshold for selection
@export var upper_bound: float = 0.5

## Falloff distance for smooth transitions
@export var edge_falloff: float = 0.0

func _init() -> void:
	module_type = ModuleType.SELECT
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
		push_error("SelectSelector: All source modules (source0, source1, control) must be set")
		return 0.0

	var control_value: float = source_modules[2].get_value(x, y, z)

	# Determine alpha (blend factor)
	var alpha: float

	if edge_falloff > 0.0:
		# Smooth selection with falloff
		if control_value < (lower_bound - edge_falloff):
			# Fully in source 0 range
			return source_modules[0].get_value(x, y, z)
		elif control_value < (lower_bound + edge_falloff):
			# Transitioning from source 0 to source 1 (lower edge)
			var lower_curve: float = lower_bound - edge_falloff
			var upper_curve: float = lower_bound + edge_falloff
			alpha = NoiseUtils.scurve3((control_value - lower_curve) / (upper_curve - lower_curve))
		elif control_value < (upper_bound - edge_falloff):
			# Fully in source 1 range
			return source_modules[1].get_value(x, y, z)
		elif control_value < (upper_bound + edge_falloff):
			# Transitioning from source 1 to source 0 (upper edge)
			var lower_curve: float = upper_bound - edge_falloff
			var upper_curve: float = upper_bound + edge_falloff
			alpha = 1.0 - NoiseUtils.scurve3((control_value - lower_curve) / (upper_curve - lower_curve))
		else:
			# Fully in source 0 range
			return source_modules[0].get_value(x, y, z)

		# Blend between the two sources
		var value0: float = source_modules[0].get_value(x, y, z)
		var value1: float = source_modules[1].get_value(x, y, z)
		return NoiseUtils.lerp(value0, value1, alpha)
	else:
		# Hard selection (no falloff)
		if control_value >= lower_bound and control_value <= upper_bound:
			return source_modules[1].get_value(x, y, z)
		else:
			return source_modules[0].get_value(x, y, z)
