@tool
extends "res://addons/gpu_noise/core/noise_module.gd"
class_name RidgedMultiNoise
## Ridged multifractal noise generator module.
##
## Generates 3-dimensional ridged-multifractal noise. This noise creates sharp
## ridges and valleys, making it ideal for generating mountainous terrain,
## rocky surfaces, and other sharp, craggy features.
##
## The ridged effect comes from inverting the absolute value of the noise,
## which creates sharp creases at the zero crossings.

## Frequency of the first octave
@export var frequency: float = 1.0

## Frequency multiplier between successive octaves (typically 2.0)
@export var lacunarity: float = 2.0

## Number of octaves that generate the ridged noise
@export_range(1, 30) var octave_count: int = 6

## Quality of the ridged noise
@export var quality: NoiseUtils.NoiseQuality = NoiseUtils.STANDARD

## Spectral weights for each octave
var spectral_weights: Array[float] = []

func _init() -> void:
	module_type = ModuleType.RIDGED_MULTI
	source_modules = []
	_calculate_spectral_weights()

## Calculate spectral weights for each octave
func _calculate_spectral_weights() -> void:
	# Calculate weight for each octave
	spectral_weights.clear()
	var h: float = 1.0  # Fractal increment parameter

	var freq: float = 1.0
	for i in range(30):  # Max octaves
		# Compute weight for each frequency
		spectral_weights.append(pow(freq, -h))
		freq *= lacunarity

func get_value(x: float, y: float, z: float) -> float:
	x *= frequency
	y *= frequency
	z *= frequency

	var value: float = 0.0
	var weight: float = 1.0

	# Used to weight each octave by the previous octave's signal
	var signal: float
	var offset: float = 1.0
	var gain: float = 2.0

	for octave in range(octave_count):
		# Get coherent noise
		signal = NoiseUtils.gradient_coherent_noise_3d(x, y, z, (seed + octave), quality)

		# Make the ridges
		signal = abs(signal)
		signal = offset - signal

		# Square the signal to increase sharpness of ridges
		signal *= signal

		# Weight successive octaves by previous octave's signal
		signal *= weight

		# Update weight for next octave
		# Prevent runaway values
		weight = signal * gain
		weight = clampf(weight, 0.0, 1.0)

		# Add signal to output value
		value += signal * spectral_weights[octave]

		# Move to next octave
		x *= lacunarity
		y *= lacunarity
		z *= lacunarity
	}

	# Scale and offset to bring into [-1, 1] range
	return (value * 1.25) - 1.0
