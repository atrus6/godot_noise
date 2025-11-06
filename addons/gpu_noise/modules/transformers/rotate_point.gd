@tool
extends "res://addons/gpu_noise/core/noise_module.gd"
class_name RotatePointTransformer
## Rotate point transformer module.
##
## Rotates the input coordinates around the origin using
## Euler angles before passing them to the source module.
##
## This allows you to rotate noise patterns in 3D space.
## Rotation order is: X (pitch), then Y (yaw), then Z (roll).

## X-axis rotation angle in degrees (pitch)
@export var x_angle: float = 0.0

## Y-axis rotation angle in degrees (yaw)
@export var y_angle: float = 0.0

## Z-axis rotation angle in degrees (roll)
@export var z_angle: float = 0.0

# Cached rotation matrix values
var _x_cos: float = 1.0
var _y_cos: float = 1.0
var _z_cos: float = 1.0
var _x_sin: float = 0.0
var _y_sin: float = 0.0
var _z_sin: float = 0.0

# Cached angles to detect changes
var _cached_x_angle: float = 0.0
var _cached_y_angle: float = 0.0
var _cached_z_angle: float = 0.0

func _init() -> void:
	module_type = ModuleType.ROTATE_POINT
	source_modules.resize(1)
	_update_rotation_matrix()

func get_source_module_count() -> int:
	return 1

## Update the cached rotation matrix values
func _update_rotation_matrix() -> void:
	if x_angle != _cached_x_angle or y_angle != _cached_y_angle or z_angle != _cached_z_angle:
		var x_rad: float = deg_to_rad(x_angle)
		var y_rad: float = deg_to_rad(y_angle)
		var z_rad: float = deg_to_rad(z_angle)

		_x_cos = cos(x_rad)
		_y_cos = cos(y_rad)
		_z_cos = cos(z_rad)
		_x_sin = sin(x_rad)
		_y_sin = sin(y_rad)
		_z_sin = sin(z_rad)

		_cached_x_angle = x_angle
		_cached_y_angle = y_angle
		_cached_z_angle = z_angle

func get_value(x: float, y: float, z: float) -> float:
	if not source_modules[0]:
		push_error("RotatePointTransformer: Source module not set")
		return 0.0

	# Update rotation matrix if angles changed
	_update_rotation_matrix()

	# Rotate around X axis
	var nx: float = x
	var ny: float = y * _x_cos - z * _x_sin
	var nz: float = y * _x_sin + z * _x_cos

	# Rotate around Y axis
	x = nz * _y_sin + nx * _y_cos
	z = nz * _y_cos - nx * _y_sin
	y = ny

	# Rotate around Z axis
	nx = x * _z_cos - y * _z_sin
	ny = x * _z_sin + y * _z_cos
	nz = z

	return source_modules[0].get_value(nx, ny, nz)
