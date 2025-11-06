@tool
extends "res://addons/gpu_noise/core/noise_module.gd"
class_name PerlinNoise
## Perlin noise generator module.
##
## Generates 3-dimensional Perlin noise. Perlin noise is smooth, naturally-looking
## noise that is commonly used in procedural content generation.
##
## This coherent-noise function has a wide variety of uses such as generating terrain
## heightmaps, textures, and special effects.

## Frequency of the first octave
@export var frequency: float = 1.0

## Frequency multiplier between successive octaves (typically 2.0)
@export var lacunarity: float = 2.0

## Persistence value determines how quickly amplitudes fall for successive octaves
@export_range(0.0, 1.0) var persistence: float = 0.5

## Number of octaves that generate the Perlin noise
@export_range(1, 30) var octave_count: int = 6

## Quality of the Perlin noise
@export var quality: NoiseUtils.NoiseQuality = NoiseUtils.NoiseQuality.STANDARD

func _init() -> void:
	module_type = ModuleType.PERLIN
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

		# Add noise to accumulated value
		value += signal * cur_persistence

		# Move to next octave
		x *= lacunarity
		y *= lacunarity
		z *= lacunarity
		cur_persistence *= persistence

	return value
