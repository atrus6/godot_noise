@tool
extends "res://addons/gpu_noise/core/noise_module.gd"
class_name VoronoiNoise
## Voronoi (cellular) noise generator module.
##
## Generates 3-dimensional Voronoi/cellular noise. This noise creates a pattern
## of cells, each containing a randomly positioned feature point. The noise value
## is based on the distance to the nearest feature point.
##
## Voronoi diagrams are excellent for creating cellular patterns, cracked ground,
## reptile skin, stone walls, and other irregular tessellated patterns.

## Frequency of the seed points
@export var frequency: float = 1.0

## Displacement value - controls how much each cell's value can vary
@export var displacement: float = 1.0

## Distance function to use
enum DistanceFunction {
	EUCLIDEAN,    # Standard Euclidean distance
	MANHATTAN,    # Manhattan (city block) distance
	CHEBYSHEV     # Chebyshev (chessboard) distance
}

## Which distance function to use for calculating cell distances
@export var distance_function: DistanceFunction = DistanceFunction.EUCLIDEAN

## Enable distance to edge (creates cell boundaries)
@export var enable_distance: bool = false

func _init() -> void:
	module_type = ModuleType.VORONOI
	source_modules = []

func get_value(x: float, y: float, z: float) -> float:
	x *= frequency
	y *= frequency
	z *= frequency

	var x_int: int = int(floor(x)) if x > 0.0 else int(floor(x)) - 1
	var y_int: int = int(floor(y)) if y > 0.0 else int(floor(y)) - 1
	var z_int: int = int(floor(z)) if z > 0.0 else int(floor(z)) - 1

	var min_dist: float = 2147483647.0
	var x_candidate: float = 0.0
	var y_candidate: float = 0.0
	var z_candidate: float = 0.0

	# Check the 3x3x3 cube of cells around the input point
	for z_cur in range(z_int - 2, z_int + 3):
		for y_cur in range(y_int - 2, y_int + 3):
			for x_cur in range(x_int - 2, x_int + 3):
				# Get position of random point in this cube
				var x_pos: float = float(x_cur) + _value_noise_3d(x_cur, y_cur, z_cur)
				var y_pos: float = float(y_cur) + _value_noise_3d(x_cur, y_cur, z_cur + 1)
				var z_pos: float = float(z_cur) + _value_noise_3d(x_cur, y_cur, z_cur + 2)

				# Calculate distance to this point
				var x_dist: float = x_pos - x
				var y_dist: float = y_pos - y
				var z_dist: float = z_pos - z

				var dist: float = _calculate_distance(x_dist, y_dist, z_dist)

				if dist < min_dist:
					# This point is closer, so record it
					min_dist = dist
					x_candidate = x_pos
					y_candidate = y_pos
					z_candidate = z_pos

	var value: float
	if enable_distance:
		# Return distance to nearest point
		value = min_dist
	else:
		# Return the feature point's value displaced by random amount
		value = _value_noise_3d(int(floor(x_candidate)), int(floor(y_candidate)), int(floor(z_candidate)))
		value = value * displacement

	return value

## Helper function to get value noise at integer coordinates
func _value_noise_3d(x: int, y: int, z: int) -> float:
	return NoiseUtils.value_noise_3d(x, y, z, seed)

## Calculate distance based on selected distance function
func _calculate_distance(x_dist: float, y_dist: float, z_dist: float) -> float:
	match distance_function:
		DistanceFunction.EUCLIDEAN:
			return sqrt(x_dist * x_dist + y_dist * y_dist + z_dist * z_dist)
		DistanceFunction.MANHATTAN:
			return abs(x_dist) + abs(y_dist) + abs(z_dist)
		DistanceFunction.CHEBYSHEV:
			return max(abs(x_dist), max(abs(y_dist), abs(z_dist)))
		_:
			return sqrt(x_dist * x_dist + y_dist * y_dist + z_dist * z_dist)
