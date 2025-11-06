@tool
extends "res://addons/gpu_noise/core/noise_module.gd"
class_name BillowNoise
## Billow noise generator module.
##
## Generates 3-dimensional "billowy" noise. Billow noise is a type of noise that
## produces puffy, cloud-like formations. It's similar to Perlin noise but uses
## the absolute value of each octave, which creates the billowy appearance.
##
## This noise is excellent for generating clouds, rock formations, and other
## irregular natural patterns.

## Frequency of the first octave
@export var frequency: float = 1.0

## Frequency multiplier between successive octaves (typically 2.0)
@export var lacunarity: float = 2.0

## Persistence value determines how quickly amplitudes fall for successive octaves
@export_range(0.0, 1.0) var persistence: float = 0.5

## Number of octaves that generate the billow noise
@export_range(1, 30) var octave_count: int = 6

## Quality of the billow noise
@export var quality: NoiseUtils.NoiseQuality = NoiseUtils.NoiseQuality.STANDARD

func _init() -> void:
	module_type = ModuleType.BILLOW
	source_modules = []

func get_value(x: float, y: float, z: float) -> float:
	var value: float = 0.0
	var cur_persistence: float = 1.0

	x *= frequency
	y *= frequency
	z *= frequency

	for octave in range(octave_count):
		# Get noise value
		var signal: float = NoiseUtils.gradient_coherent_noise_3d(x, y, z, (seed + octave), quality)

		# Make the signal billowy by taking absolute value and shifting
		signal = 2.0 * abs(signal) - 1.0

		# Add signal to accumulated value
		value += signal * cur_persistence

		# Move to next octave
		x *= lacunarity
		y *= lacunarity
		z *= lacunarity
		cur_persistence *= persistence

	# Scale the result to keep it roughly in [-1, 1] range
	value += 0.5

	return value
