extends GPUParticles3D

## Tiny glowing motes for a light: copies the owning light's color onto the
## particles and restarts the emitter whenever that color changes, so the
## motes always "respect" the light they sit on.
## Expects: parent = Light3D, and own draw-pass mesh using a material with
## vertex_color_use_as_albedo = true.
## Light3D has no color-change signal, so the color is tracked each frame.

var _light: Light3D
var _last_color: Color = Color(0, 0, 0, 0)


func _ready() -> void:
	_light = get_parent() as Light3D
	_apply_color()


func _process(_delta: float) -> void:
	if _light == null:
		_light = get_parent() as Light3D
		if _light == null:
			return
	if _light.light_color != _last_color:
		_apply_color()
		restart()


func _apply_color() -> void:
	if _light == null:
		return
	var c: Color = _light.light_color
	_last_color = c
	process_material.color = c
	var mesh: Mesh = draw_pass_1
	if mesh:
		for i: int in range(mesh.get_surface_count()):
			var mat: Material = mesh.surface_get_material(i)
			if mat is BaseMaterial3D:
				(mat as BaseMaterial3D).albedo_color = c
