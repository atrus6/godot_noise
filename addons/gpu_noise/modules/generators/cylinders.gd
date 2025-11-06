@tool
extends "res://addons/gpu_noise/core/noise_module.gd"
class_name CylindersNoise
## Concentric cylinders generator module.
##
## Generates a pattern of concentric cylinders aligned along the Z axis.
## The output value is based on the distance from the Z axis.
##
## Useful for creating wood grain patterns, ripples, or other radial effects.

## Frequency of the cylinders (how tightly packed they are)
@export var frequency: float = 1.0

func _init() -> void:
	module_type = ModuleType.CYLINDERS
	source_modules = []

func get_value(x: float, y: float, z: float) -> float:
	x *= frequency
	y *= frequency

	# Calculate distance from Z axis
	var dist_from_center: float = sqrt(x * x + y * y)

	# Calculate distance from nearest cylinder surface
	var dist_from_smaller_sphere: float = dist_from_center - floor(dist_from_center)
	var dist_from_larger_sphere: float = 1.0 - dist_from_smaller_sphere
	var nearest_dist: float = min(dist_from_smaller_sphere, dist_from_larger_sphere)

	# Map to [-1, 1] range
	return 1.0 - (nearest_dist * 4.0)
