@tool
extends Node3D
## Example script demonstrating GPU noise system usage.
##
## This script shows how to create various noise modules, chain them together,
## and generate noise textures for display.

@export var example_type: String = "perlin":
	set(value):
		example_type = value
		if is_inside_tree():
			_generate_example()

@export var regenerate: bool = false:
	set(value):
		if value and is_inside_tree():
			_generate_example()

@export var texture_size: int = 512
@export var noise_bounds: Vector4 = Vector4(-2.0, 2.0, -2.0, 2.0)  # x_min, x_max, y_min, y_max

var mesh_instance: MeshInstance3D
var material: StandardMaterial3D

func _ready() -> void:
	_setup_display()
	_generate_example()

func _setup_display() -> void:
	# Create a mesh to display the noise texture
	if not mesh_instance:
		mesh_instance = MeshInstance3D.new()
		add_child(mesh_instance)
		mesh_instance.owner = get_tree().edited_scene_root if Engine.is_editor_hint() else owner

	# Create a plane mesh
	var plane_mesh: PlaneMesh = PlaneMesh.new()
	plane_mesh.size = Vector2(4, 4)
	mesh_instance.mesh = plane_mesh

	# Create material
	if not material:
		material = StandardMaterial3D.new()
		material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		mesh_instance.material_override = material

func _generate_example() -> void:
	print("Generating noise example: ", example_type)

	var module: NoiseModule

	match example_type:
		"perlin":
			module = _create_perlin_example()
		"billow":
			module = _create_billow_example()
		"ridged":
			module = _create_ridged_example()
		"voronoi":
			module = _create_voronoi_example()
		"turbulent_perlin":
			module = _create_turbulent_perlin_example()
		"terraced":
			module = _create_terraced_example()
		"combined":
			module = _create_combined_example()
		"blended":
			module = _create_blended_example()
		_:
			print("Unknown example type: ", example_type)
			return

	# Generate the texture
	var renderer: NoiseRenderer = NoiseRenderer.new()
	var bounds: Dictionary = {
		"x_min": noise_bounds.x,
		"x_max": noise_bounds.y,
		"y_min": noise_bounds.z,
		"y_max": noise_bounds.w
	}

	var image: Image = renderer.generate_2d(module, texture_size, texture_size, bounds, 0.0)

	if image:
		var texture: ImageTexture = ImageTexture.create_from_image(image)
		material.albedo_texture = texture
		print("Noise texture generated successfully!")
	else:
		push_error("Failed to generate noise texture")

## Simple Perlin noise
func _create_perlin_example() -> NoiseModule:
	var perlin: PerlinNoise = PerlinNoise.new()
	perlin.frequency = 1.0
	perlin.octave_count = 6
	perlin.persistence = 0.5
	perlin.lacunarity = 2.0
	return perlin

## Billow noise (cloudy appearance)
func _create_billow_example() -> NoiseModule:
	var billow: BillowNoise = BillowNoise.new()
	billow.frequency = 1.0
	billow.octave_count = 6
	billow.persistence = 0.5
	return billow

## Ridged multifractal (mountainous terrain)
func _create_ridged_example() -> NoiseModule:
	var ridged: RidgedMultiNoise = RidgedMultiNoise.new()
	ridged.frequency = 1.0
	ridged.octave_count = 6
	return ridged

## Voronoi/cellular noise
func _create_voronoi_example() -> NoiseModule:
	var voronoi: VoronoiNoise = VoronoiNoise.new()
	voronoi.frequency = 2.0
	voronoi.displacement = 1.0
	return voronoi

## Perlin noise with turbulence
func _create_turbulent_perlin_example() -> NoiseModule:
	var perlin: PerlinNoise = PerlinNoise.new()
	perlin.frequency = 1.0
	perlin.octave_count = 4

	var turbulence: TurbulenceModifier = TurbulenceModifier.new()
	turbulence.set_source_module(0, perlin)
	turbulence.power = 0.5
	turbulence.frequency = 2.0
	turbulence.roughness = 3

	return turbulence

## Terraced noise (creates stepped plateaus)
func _create_terraced_example() -> NoiseModule:
	var perlin: PerlinNoise = PerlinNoise.new()
	perlin.frequency = 1.0
	perlin.octave_count = 6

	var terrace: TerraceModifier = TerraceModifier.new()
	terrace.set_source_module(0, perlin)
	terrace.control_points = PackedFloat32Array([
		-1.0, -0.75, -0.5, -0.25, 0.0, 0.25, 0.5, 0.75, 1.0
	])

	return terrace

## Combined noise (adding two noise types)
func _create_combined_example() -> NoiseModule:
	var perlin: PerlinNoise = PerlinNoise.new()
	perlin.frequency = 2.0
	perlin.octave_count = 4

	var billow: BillowNoise = BillowNoise.new()
	billow.frequency = 4.0
	billow.octave_count = 3

	# Scale the billow noise down
	var scale_bias: ScaleBiasModifier = ScaleBiasModifier.new()
	scale_bias.set_source_module(0, billow)
	scale_bias.scale = 0.3
	scale_bias.bias = 0.0

	# Add them together
	var add: AddCombiner = AddCombiner.new()
	add.set_source_module(0, perlin)
	add.set_source_module(1, scale_bias)

	return add

## Blended noise (smooth transition between two types)
func _create_blended_example() -> NoiseModule:
	# Create two base noise types
	var perlin: PerlinNoise = PerlinNoise.new()
	perlin.frequency = 1.0

	var voronoi: VoronoiNoise = VoronoiNoise.new()
	voronoi.frequency = 2.0

	# Create a control module for blending
	var control: PerlinNoise = PerlinNoise.new()
	control.frequency = 0.5
	control.octave_count = 2

	# Blend between them
	var blend: BlendSelector = BlendSelector.new()
	blend.set_source_module(0, perlin)
	blend.set_source_module(1, voronoi)
	blend.set_control_module(control)

	return blend
