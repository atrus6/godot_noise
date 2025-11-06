@tool
extends "res://addons/gpu_noise/core/noise_module.gd"
class_name TerraceModifier
## Terrace modifier module.
##
## Maps the output value from its source module onto a terrace-forming curve.
## This creates flat regions (terraces) separated by steep slopes, similar to
## rice terraces or geological strata.
##
## Control points define the terrace levels. The noise is remapped to snap
## to these levels, creating the terraced appearance.

## Control points that define the terrace levels (must be sorted)
@export var control_points: PackedFloat32Array = PackedFloat32Array([
	-1.0, -0.5, 0.0, 0.5, 1.0
])

## If true, inverts the terrace (steep parts become flat and vice versa)
@export var invert_terraces: bool = false

func _init() -> void:
	module_type = ModuleType.TERRACE
	source_modules.resize(1)

func get_source_module_count() -> int:
	return 1

## Add a control point
func add_control_point(value: float) -> void:
	control_points.append(value)
	control_points.sort()

## Clear all control points
func clear_control_points() -> void:
	control_points.clear()

func get_value(x: float, y: float, z: float) -> float:
	if not source_modules[0]:
		push_error("TerraceModifier: Source module not set")
		return 0.0

	if control_points.size() < 2:
		push_error("TerraceModifier: At least 2 control points required")
		return source_modules[0].get_value(x, y, z)

	var source_value: float = source_modules[0].get_value(x, y, z)

	# Find the control points that bound the source value
	var index_pos: int = 0
	for i in range(control_points.size()):
		if source_value < control_points[i]:
			break
		index_pos = i

	# Clamp to valid range
	var index0: int = clampi(index_pos, 0, control_points.size() - 1)
	var index1: int = clampi(index_pos + 1, 0, control_points.size() - 1)

	# If out of bounds, return the nearest control point
	if index0 == index1:
		return control_points[index1]

	# Get the two bounding control points
	var value0: float = control_points[index0]
	var value1: float = control_points[index1]

	# Calculate interpolation value
	var alpha: float = (source_value - value0) / (value1 - value0)

	if invert_terraces:
		alpha = 1.0 - alpha
		# Use cubic interpolation for inverted terraces
		alpha = alpha * alpha * (3.0 - 2.0 * alpha)
	else:
		# Use cubic interpolation
		alpha = alpha * alpha * (3.0 - 2.0 * alpha)

	# Linearly interpolate between the two values
	return NoiseUtils.lerp(value0, value1, alpha)
