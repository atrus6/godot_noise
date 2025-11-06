@tool
extends "res://addons/gpu_noise/core/noise_module.gd"
class_name DisplaceTransformer
## Displace transformer module.
##
## Uses three displacement modules to perturb the input coordinates
## before passing them to the source module.
##
## Each displacement module provides an offset for one axis:
## - X displacement module offsets the X coordinate
## - Y displacement module offsets the Y coordinate
## - Z displacement module offsets the Z coordinate
##
## This is similar to Turbulence but allows you to use any modules
## for displacement, not just Perlin noise.

func _init() -> void:
	module_type = ModuleType.DISPLACE
	# [0] = source, [1] = x displace, [2] = y displace, [3] = z displace
	source_modules.resize(4)

func get_source_module_count() -> int:
	return 4

## Set the X displacement module
func set_x_displace_module(module: NoiseModule) -> void:
	source_modules[1] = module

## Set the Y displacement module
func set_y_displace_module(module: NoiseModule) -> void:
	source_modules[2] = module

## Set the Z displacement module
func set_z_displace_module(module: NoiseModule) -> void:
	source_modules[3] = module

## Get the X displacement module
func get_x_displace_module() -> NoiseModule:
	return source_modules[1]

## Get the Y displacement module
func get_y_displace_module() -> NoiseModule:
	return source_modules[2]

## Get the Z displacement module
func get_z_displace_module() -> NoiseModule:
	return source_modules[3]

func get_value(x: float, y: float, z: float) -> float:
	if not source_modules[0]:
		push_error("DisplaceTransformer: Source module not set")
		return 0.0

	if not source_modules[1] or not source_modules[2] or not source_modules[3]:
		push_error("DisplaceTransformer: All displacement modules must be set")
		return 0.0

	# Get displacement values for each axis
	var x_displace: float = source_modules[1].get_value(x, y, z)
	var y_displace: float = source_modules[2].get_value(x, y, z)
	var z_displace: float = source_modules[3].get_value(x, y, z)

	# Apply displacement to coordinates
	return source_modules[0].get_value(
		x + x_displace,
		y + y_displace,
		z + z_displace
	)
