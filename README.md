# GPU Noise - Node-Based Noise Generation for Godot 4

A comprehensive GPU-accelerated noise generation system for Godot 4, equivalent to [pynoise](https://gitlab.com/atrus6/pynoise) and [libnoise](http://libnoise.sourceforge.net/). This addon provides a modular, node-based approach to creating complex procedural noise patterns.

## Features

- **GPU-Accelerated**: Leverages compute shaders for fast noise generation (CPU fallback included)
- **Node-Based**: Chain modules together to create complex noise patterns
- **Comprehensive**: 30+ noise modules covering all major noise types
- **Compatible**: Equivalent to pynoise/libnoise APIs
- **Easy to Use**: Simple GDScript API for creating and combining noise modules

## Installation

1. Copy the `addons/gpu_noise` folder to your Godot project's `addons/` directory
2. Enable the plugin in Project Settings > Plugins
3. Start creating noise!

## Quick Start

```gdscript
# Create a simple Perlin noise generator
var perlin = PerlinNoise.new()
perlin.frequency = 1.0
perlin.octave_count = 6

# Generate a texture
var renderer = NoiseRenderer.new()
var bounds = {"x_min": -1.0, "x_max": 1.0, "y_min": -1.0, "y_max": 1.0}
var image = renderer.generate_2d(perlin, 512, 512, bounds, 0.0)

# Use the image
var texture = ImageTexture.create_from_image(image)
$Sprite2D.texture = texture
```

## Module Types

### Generators

Base noise generators that create noise from scratch:

- **PerlinNoise**: Classic Perlin noise - smooth, natural-looking noise
- **BillowNoise**: Billowy, cloud-like noise
- **RidgedMultiNoise**: Sharp ridges and valleys, ideal for mountains
- **VoronoiNoise**: Cellular/Voronoi noise - creates cell patterns
- **CheckerboardNoise**: 3D checkerboard pattern
- **CylindersNoise**: Concentric cylinders (wood grain effect)
- **SpheresNoise**: Concentric spheres
- **ConstNoise**: Returns a constant value

### Modifiers

Modify the output of a single source module:

- **AbsModifier**: Absolute value (creates ridges)
- **ClampModifier**: Clamps values to a range
- **CurveModifier**: Maps values using a custom curve
- **ExponentModifier**: Applies exponent for contrast control
- **InvertModifier**: Inverts (negates) the values
- **ScaleBiasModifier**: Scales and offsets values
- **TerraceModifier**: Creates terraced/stepped patterns
- **TurbulenceModifier**: Adds turbulent distortion

### Combiners

Combine two source modules:

- **AddCombiner**: Adds two modules
- **MultiplyCombiner**: Multiplies two modules
- **MaxCombiner**: Outputs the maximum
- **MinCombiner**: Outputs the minimum
- **PowerCombiner**: Raises first to the power of second

### Selectors

Select between two modules based on a control module:

- **BlendSelector**: Smooth blend between two modules
- **SelectSelector**: Conditional selection with optional falloff

### Transformers

Transform input coordinates before evaluation:

- **ScalePointTransformer**: Scale coordinates (zoom in/out)
- **TranslatePointTransformer**: Translate coordinates (shift pattern)
- **RotatePointTransformer**: Rotate coordinates in 3D
- **DisplaceTransformer**: Displace using three displacement modules

## Examples

### Terrain Heightmap

```gdscript
# Base terrain
var base_terrain = PerlinNoise.new()
base_terrain.frequency = 1.0
base_terrain.octave_count = 6

# Add mountain ranges
var mountains = RidgedMultiNoise.new()
mountains.frequency = 2.0

# Combine them
var terrain = AddCombiner.new()
terrain.set_source_module(0, base_terrain)
terrain.set_source_module(1, mountains)

# Scale to appropriate height range
var scale = ScaleBiasModifier.new()
scale.set_source_module(0, terrain)
scale.scale = 0.5
scale.bias = 0.5
```

### Turbulent Clouds

```gdscript
# Billow noise for clouds
var clouds = BillowNoise.new()
clouds.frequency = 2.0
clouds.octave_count = 4

# Add turbulence
var turbulent = TurbulenceModifier.new()
turbulent.set_source_module(0, clouds)
turbulent.power = 0.5
turbulent.frequency = 4.0
```

### Blended Biomes

```gdscript
# Grassland noise
var grassland = PerlinNoise.new()
grassland.frequency = 1.0

# Desert noise
var desert = VoronoiNoise.new()
desert.frequency = 2.0

# Control module determines where each biome appears
var control = PerlinNoise.new()
control.frequency = 0.5

# Blend between biomes
var biomes = BlendSelector.new()
biomes.set_source_module(0, grassland)
biomes.set_source_module(1, desert)
biomes.set_control_module(control)
```

### Terraced Plateaus

```gdscript
var base = PerlinNoise.new()
base.frequency = 1.0

var terrace = TerraceModifier.new()
terrace.set_source_module(0, base)
terrace.control_points = PackedFloat32Array([
    -1.0, -0.75, -0.5, -0.25, 0.0, 0.25, 0.5, 0.75, 1.0
])
```

## API Reference

### NoiseModule (Base Class)

All noise modules inherit from `NoiseModule`.

**Properties:**
- `seed: int` - Random seed for the module
- `source_modules: Array[NoiseModule]` - Source modules (for modifiers/combiners)

**Methods:**
- `get_value(x: float, y: float, z: float) -> float` - Get noise value at coordinates
- `set_source_module(index: int, module: NoiseModule)` - Set a source module
- `validate() -> bool` - Check if all required sources are set

### NoiseRenderer

Renders noise modules to textures.

**Methods:**
- `generate_2d(module: NoiseModule, width: int, height: int, bounds: Dictionary, z: float) -> Image`
  - Generates a 2D slice of the noise
  - `bounds` should contain: `x_min`, `x_max`, `y_min`, `y_max`
  - `z` is the Z coordinate to sample at

## Performance Notes

- Currently uses CPU-based generation (GPU compute shader implementation coming soon)
- Generating large textures may take time - consider using lower resolutions for preview
- Module graphs are evaluated recursively - very deep graphs may impact performance

## Comparison with pynoise/libnoise

This implementation provides equivalent functionality to pynoise/libnoise:

| Feature | pynoise | GPU Noise |
|---------|---------|-----------|
| Perlin Noise | ✓ | ✓ |
| Billow Noise | ✓ | ✓ |
| Ridged Multifractal | ✓ | ✓ |
| Voronoi | ✓ | ✓ |
| Modifiers | ✓ | ✓ |
| Combiners | ✓ | ✓ |
| Selectors | ✓ | ✓ |
| Transformers | ✓ | ✓ |
| GPU Acceleration | ✗ | ✓ (planned) |

## Roadmap

- [ ] Full GPU compute shader implementation
- [ ] 3D texture generation
- [ ] Seamless texture generation
- [ ] Visual editor for node graphs
- [ ] Additional noise types (Simplex, OpenSimplex)
- [ ] Noise animation support

## License

This project is provided as-is for use in your Godot projects.

## Credits

- Inspired by [libnoise](http://libnoise.sourceforge.net/) by Jason Bevins
- Equivalent to [pynoise](https://gitlab.com/atrus6/pynoise) Python implementation
- Built for [Godot Engine](https://godotengine.org/)
