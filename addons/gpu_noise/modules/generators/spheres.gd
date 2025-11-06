@tool
extends "res://addons/gpu_noise/core/noise_module.gd"
class_name SpheresNoise
## Concentric spheres generator module.
##
## Generates a pattern of concentric spheres centered at the origin.
## The output value is based on the distance from the origin.
##
## Useful for creating radial gradients, planetary rings, or other
## spherically-symmetric patterns.

## Frequency of the spheres (how tightly packed they are)
@export var frequency: float = 1.0

func _init() -> void:
	module_type = ModuleType.SPHERES
	source_modules = []

func get_value(x: float, y: float, z: float) -> float:
	x *= frequency
	y *= frequency
	z *= frequency

	# Calculate distance from origin
	var dist_from_center: float = sqrt(x * x + y * y + z * z)

	# Calculate distance from nearest sphere surface
	var dist_from_smaller_sphere: float = dist_from_center - floor(dist_from_center)
	var dist_from_larger_sphere: float = 1.0 - dist_from_smaller_sphere
	var nearest_dist: float = min(dist_from_smaller_sphere, dist_from_larger_sphere)

	# Map to [-1, 1] range
	return 1.0 - (nearest_dist * 4.0)
