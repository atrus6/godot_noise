@tool
extends "res://addons/gpu_noise/core/noise_module.gd"
class_name CheckerboardNoise
## Checkerboard pattern generator module.
##
## Generates a 3D checkerboard pattern. This module outputs alternating values
## of -1.0 and +1.0 in a regular cubic grid pattern.
##
## Useful for testing, creating tiled patterns, or as a base for more complex effects.

func _init() -> void:
	module_type = ModuleType.CHECKERBOARD
	source_modules = []

func get_value(x: float, y: float, z: float) -> float:
	var x_int: int = int(floor(x)) if x > 0.0 else int(floor(x)) - 1
	var y_int: int = int(floor(y)) if y > 0.0 else int(floor(y)) - 1
	var z_int: int = int(floor(z)) if z > 0.0 else int(floor(z)) - 1

	# XOR the integer coordinates to create checkerboard pattern
	if (x_int ^ y_int ^ z_int) & 1:
		return -1.0
	else:
		return 1.0
