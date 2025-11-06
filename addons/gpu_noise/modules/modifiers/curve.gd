@tool
extends "res://addons/gpu_noise/core/noise_module.gd"
class_name CurveModifier
## Curve modifier module.
##
## Maps the output value from its source module onto an arbitrary function curve.
## The curve is defined by control points (input_value, output_value pairs).
## Values between control points are linearly interpolated.
##
## This allows precise control over how input values are remapped,
## useful for creating custom contrast curves, color gradients, or
## specific value distributions.

## Control points defining the curve (each point is [input, output])
## The array should be in format: [input0, output0, input1, output1, ...]
@export var control_points: PackedFloat32Array = PackedFloat32Array([
	-1.0, -1.0,
	0.0, 0.0,
	1.0, 1.0
])

func _init() -> void:
	module_type = ModuleType.CURVE
	source_modules.resize(1)

func get_source_module_count() -> int:
	return 1

## Add a control point to the curve
func add_control_point(input_value: float, output_value: float) -> void:
	# Add the point
	control_points.append(input_value)
	control_points.append(output_value)

	# Sort by input value (bubble sort for simplicity)
	_sort_control_points()

## Sort control points by input value
func _sort_control_points() -> void:
	var count: int = control_points.size() / 2
	if count < 2:
		return

	for i in range(count - 1):
		for j in range(count - i - 1):
			var idx1: int = j * 2
			var idx2: int = (j + 1) * 2

			if control_points[idx1] > control_points[idx2]:
				# Swap input values
				var temp_input: float = control_points[idx1]
				control_points[idx1] = control_points[idx2]
				control_points[idx2] = temp_input

				# Swap output values
				var temp_output: float = control_points[idx1 + 1]
				control_points[idx1 + 1] = control_points[idx2 + 1]
				control_points[idx2 + 1] = temp_output

## Clear all control points
func clear_control_points() -> void:
	control_points.clear()

func get_value(x: float, y: float, z: float) -> float:
	if not source_modules[0]:
		push_error("CurveModifier: Source module not set")
		return 0.0

	var count: int = control_points.size() / 2
	if count < 2:
		push_error("CurveModifier: At least 2 control points required")
		return source_modules[0].get_value(x, y, z)

	var source_value: float = source_modules[0].get_value(x, y, z)

	# Find the control points that bound the source value
	var index_pos: int = 0
	for i in range(count):
		var input_value: float = control_points[i * 2]
		if source_value < input_value:
			break
		index_pos = i

	# Clamp to valid range
	var index0: int = clampi(index_pos, 0, count - 1)
	var index1: int = clampi(index_pos + 1, 0, count - 1)

	# If out of bounds, return the nearest control point's output
	if index0 == index1:
		return control_points[index1 * 2 + 1]

	# Get the two bounding control points
	var input0: float = control_points[index0 * 2]
	var output0: float = control_points[index0 * 2 + 1]
	var input1: float = control_points[index1 * 2]
	var output1: float = control_points[index1 * 2 + 1]

	# Calculate interpolation value
	var alpha: float = (source_value - input0) / (input1 - input0)

	# Linearly interpolate between the two output values
	return NoiseUtils.lerp(output0, output1, alpha)
