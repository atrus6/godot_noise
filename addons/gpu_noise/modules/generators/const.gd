@tool
extends "res://addons/gpu_noise/core/noise_module.gd"
class_name ConstNoise
## Constant value generator module.
##
## Outputs a constant value regardless of input coordinates.
## Useful as a baseline or default value in noise module graphs.

## The constant value to output
@export var constant_value: float = 0.0

func _init() -> void:
	module_type = ModuleType.CONST
	source_modules = []

func get_value(x: float, y: float, z: float) -> float:
	return constant_value
