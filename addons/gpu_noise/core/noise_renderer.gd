@tool
extends RefCounted
class_name NoiseRenderer
## Renders noise modules to textures using GPU compute shaders.
##
## This class manages the execution of noise module graphs on the GPU,
## generating noise textures efficiently using Godot's RenderingDevice API.

var rd: RenderingDevice
var shader_cache: Dictionary = {}

## Initialize the renderer
func _init() -> void:
	rd = RenderingServer.create_local_rendering_device()
	if not rd:
		push_error("Failed to create RenderingDevice for GPU noise computation")

## Generate a 2D noise texture from a module
## @param module: The root noise module to evaluate
## @param width: Width of the output texture
## @param height: Height of the output texture
## @param bounds: Dictionary with keys: x_min, x_max, y_min, y_max (world space bounds)
## @param z: The Z coordinate to sample at
## @return: An Image containing the generated noise
func generate_2d(module: NoiseModule, width: int, height: int, bounds: Dictionary, z: float = 0.0) -> Image:
	if not module.validate():
		push_error("Module validation failed")
		return null

	# For now, implement CPU-based generation
	# TODO: Implement GPU compute shader version
	return _generate_2d_cpu(module, width, height, bounds, z)

## CPU fallback for 2D generation
func _generate_2d_cpu(module: NoiseModule, width: int, height: int, bounds: Dictionary, z: float) -> Image:
	var x_min: float = bounds.get("x_min", -1.0)
	var x_max: float = bounds.get("x_max", 1.0)
	var y_min: float = bounds.get("y_min", -1.0)
	var y_max: float = bounds.get("y_max", 1.0)

	var x_extent: float = x_max - x_min
	var y_extent: float = y_max - y_min

	var data: PackedByteArray = PackedByteArray()
	data.resize(width * height * 4) # RGBA8

	for y in range(height):
		for x in range(width):
			var x_world: float = x_min + (float(x) / float(width)) * x_extent
			var y_world: float = y_min + (float(y) / float(height)) * y_extent

			var value: float = module.get_value(x_world, y_world, z)

			# Map from [-1, 1] to [0, 255]
			var byte_value: int = int(((value + 1.0) * 0.5) * 255.0)
			byte_value = clampi(byte_value, 0, 255)

			var idx: int = (y * width + x) * 4
			data[idx + 0] = byte_value
			data[idx + 1] = byte_value
			data[idx + 2] = byte_value
			data[idx + 3] = 255

	return Image.create_from_data(width, height, false, Image.FORMAT_RGBA8, data)

## Generate a 3D noise texture from a module
## @param module: The root noise module to evaluate
## @param width: Width of the output texture
## @param height: Height of the output texture
## @param depth: Depth of the output texture
## @param bounds: Dictionary with keys: x_min, x_max, y_min, y_max, z_min, z_max
## @return: An Image3D containing the generated noise
func generate_3d(module: NoiseModule, width: int, height: int, depth: int, bounds: Dictionary) -> Image:
	if not module.validate():
		push_error("Module validation failed")
		return null

	# TODO: Implement 3D generation
	push_error("3D generation not yet implemented")
	return null

## Generate a seamless 2D noise texture
## @param module: The root noise module to evaluate
## @param width: Width of the output texture
## @param height: Height of the output texture
## @return: An Image containing the generated seamless noise
func generate_seamless_2d(module: NoiseModule, width: int, height: int) -> Image:
	# TODO: Implement seamless generation using domain wrapping
	push_error("Seamless generation not yet implemented")
	return null

## Clean up resources
func cleanup() -> void:
	if rd:
		rd.free()
		rd = null
