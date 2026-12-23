class_name LightFlicker
extends Light3D

## Randomly varies a light's energy so it flickers like a flame.
## Attach to any Light3D (Omni/Spot/Directional). The light's own light_energy
## is used as the base value, so keep tuning it in the inspector as usual.

## How much of the base energy the flicker adds or removes, as a fraction.
@export_range(0.0, 1.0, 0.01) var flicker_amount: float = 0.35
## How fast the flicker wanders. Higher is more frantic.
@export_range(0.1, 20.0, 0.1) var flicker_speed: float = 2.0
## Extra per-tick randomness on top of the smooth flicker, as a fraction.
@export_range(0.0, 0.5, 0.01) var jitter_amount: float = 0.06
## How many random changes per second.
@export_range(1.0, 60.0, 1.0) var updates_per_second: float = 15.0

var _base_energy: float = 1.0
var _noise: FastNoiseLite
var _noise_time: float = 0.0
var _accum: float = 0.0


func _ready() -> void:
	_base_energy = light_energy
	_noise = FastNoiseLite.new()
	_noise.noise_type = FastNoiseLite.TYPE_SIMPLEX_SMOOTH
	_noise.frequency = 0.7
	_noise.fractal_type = FastNoiseLite.FRACTAL_FBM
	_noise.fractal_octaves = 3
	_noise.seed = randi()


func _process(delta: float) -> void:
	var step: float = 1.0 / maxf(updates_per_second, 1.0)
	_accum += delta
	if _accum < step:
		return
	_accum -= step

	# Smooth wander from noise, plus a little per-tick randomness on top.
	_noise_time += step * flicker_speed
	var offset: float = _noise.get_noise_1d(_noise_time) * flicker_amount
	offset += randf_range(-jitter_amount, jitter_amount)
	light_energy = maxf(_base_energy * (1.0 + offset), 0.0)
