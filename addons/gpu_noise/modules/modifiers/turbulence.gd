@tool
extends "res://addons/gpu_noise/core/noise_module.gd"
class_name TurbulenceModifier
## Turbulence modifier module.
##
## Randomly displaces the input coordinates before passing them to the source module.
## This creates a turbulent, swirling distortion effect. The displacement is based
## on three Perlin noise functions (one for each axis).
##
## Turbulence is excellent for adding irregularity and organic variation to patterns,
## creating effects like flames, smoke, or chaotic water.

## The source module to apply turbulence to
## (This is source_modules[0])

## Power of the turbulence (controls displacement magnitude)
@export var power: float = 1.0

## Frequency of the turbulence displacement
@export var frequency: float = 1.0

## Roughness of the turbulence (controls detail level)
@export_range(1, 30) var roughness: int = 3

## Internal noise modules for displacement
var x_distort_module: PerlinNoise
var y_distort_module: PerlinNoise
var z_distort_module: PerlinNoise

func _init() -> void:
	module_type = ModuleType.TURBULENCE
	source_modules.resize(1)

	# Create internal Perlin noise modules for displacement
	x_distort_module = PerlinNoise.new()
	y_distort_module = PerlinNoise.new()
	z_distort_module = PerlinNoise.new()

	# Use different seeds for each axis
	x_distort_module.seed = 0
	y_distort_module.seed = 1
	z_distort_module.seed = 2

	_update_distort_modules()

func _update_distort_modules() -> void:
	x_distort_module.frequency = frequency
	x_distort_module.octave_count = roughness

	y_distort_module.frequency = frequency
	y_distort_module.octave_count = roughness

	z_distort_module.frequency = frequency
	z_distort_module.octave_count = roughness

func get_source_module_count() -> int:
	return 1

func get_value(x: float, y: float, z: float) -> float:
	if not source_modules[0]:
		push_error("TurbulenceModifier: Source module not set")
		return 0.0

	# Update internal modules with current parameters
	_update_distort_modules()

	# Get displacement values for each axis
	var x0: float = x + (12414.0 / 65536.0)
	var y0: float = y + (65124.0 / 65536.0)
	var z0: float = z + (31337.0 / 65536.0)

	var x1: float = x + (26519.0 / 65536.0)
	var y1: float = y + (18128.0 / 65536.0)
	var z1: float = z + (60493.0 / 65536.0)

	var x2: float = x + (53820.0 / 65536.0)
	var y2: float = y + (11213.0 / 65536.0)
	var z2: float = z + (44845.0 / 65536.0)

	var x_distort: float = x + (x_distort_module.get_value(x0, y0, z0) * power)
	var y_distort: float = y + (y_distort_module.get_value(x1, y1, z1) * power)
	var z_distort: float = z + (z_distort_module.get_value(x2, y2, z2) * power)

	# Get the value from the source module using displaced coordinates
	return source_modules[0].get_value(x_distort, y_distort, z_distort)
