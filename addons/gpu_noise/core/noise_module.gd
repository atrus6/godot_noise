@tool
extends Resource
class_name NoiseModule
## Base class for all noise modules in the GPU noise system.
##
## This class represents a node in the noise generation graph.
## Modules can be chained together, with some modules taking
## outputs from other modules as inputs.

## The seed value for this module's random number generator
@export var seed: int = 0

## The output value range - modules output values in the range [-1, 1] by default
var output_min: float = -1.0
var output_max: float = 1.0

## Source modules that this module depends on (for modifiers, combiners, etc.)
var source_modules: Array[NoiseModule] = []

## Module type identifier for shader dispatch
enum ModuleType {
	# Generators
	PERLIN,
	BILLOW,
	RIDGED_MULTI,
	VORONOI,
	CHECKERBOARD,
	CYLINDERS,
	SPHERES,
	CONST,

	# Modifiers
	ABS,
	CLAMP,
	CURVE,
	EXPONENT,
	INVERT,
	SCALE_BIAS,
	TERRACE,
	TURBULENCE,

	# Combiners
	ADD,
	MAX,
	MIN,
	MULTIPLY,
	POWER,

	# Selectors
	BLEND,
	SELECT,

	# Transformers
	ROTATE_POINT,
	SCALE_POINT,
	TRANSLATE_POINT,
	DISPLACE
}

var module_type: ModuleType

## Virtual method to get the value at a specific 3D coordinate
## This should be overridden by subclasses
func get_value(x: float, y: float, z: float) -> float:
	push_error("NoiseModule.get_value() must be implemented by subclass")
	return 0.0

## Get the number of source modules required by this module
func get_source_module_count() -> int:
	return source_modules.size()

## Set a source module at a specific index
func set_source_module(index: int, module: NoiseModule) -> void:
	if index >= source_modules.size():
		source_modules.resize(index + 1)
	source_modules[index] = module

## Get a source module at a specific index
func get_source_module(index: int) -> NoiseModule:
	if index < source_modules.size():
		return source_modules[index]
	return null

## Validates that all required source modules are set
func validate() -> bool:
	for i in range(get_source_module_count()):
		if source_modules[i] == null:
			push_error("Source module %d is not set for %s" % [i, get_class()])
			return false
	return true
