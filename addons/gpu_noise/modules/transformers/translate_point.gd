@tool
extends "res://addons/gpu_noise/core/noise_module.gd"
class_name TranslatePointTransformer
## Translate point transformer module.
##
## Translates (offsets) the input coordinates by specified amounts
## before passing them to the source module.
##
## This effectively shifts the noise pattern in space without
## changing its frequency or characteristics.

## X-axis translation offset
@export var x_translation: float = 0.0

## Y-axis translation offset
@export var y_translation: float = 0.0

## Z-axis translation offset
@export var z_translation: float = 0.0

func _init() -> void:
	module_type = ModuleType.TRANSLATE_POINT
	source_modules.resize(1)

func get_source_module_count() -> int:
	return 1

func get_value(x: float, y: float, z: float) -> float:
	if not source_modules[0]:
		push_error("TranslatePointTransformer: Source module not set")
		return 0.0

	return source_modules[0].get_value(
		x + x_translation,
		y + y_translation,
		z + z_translation
	)
