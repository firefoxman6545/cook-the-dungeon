class_name Player
extends CharacterBody3D
@export var interact_ray: RayCast3D
var held_item: ItemData = null


## First-person player: WASD/arrow movement plus mouse-look camera control.

const SPEED: float = 10.0
const MOUSE_SENSITIVITY: float = 0.002
const PITCH_LIMIT: float = deg_to_rad(89.0)

@onready var camera: Camera3D = $Camera3D

var _pitch: float = 0.0
## Look stays active even if the OS refuses to capture the pointer, so the
## camera always responds to the mouse. Esc releases it, a click takes it back.
var _look_enabled: bool = true


func _ready() -> void:
	_capture_mouse()


func _notification(what: int) -> void:
	# The OS drops the capture whenever the window loses focus: reclaim it,
	# unless a menu (pause) currently owns the pointer.
	if what == NOTIFICATION_APPLICATION_FOCUS_IN or what == NOTIFICATION_WM_WINDOW_FOCUS_IN:
		if _look_enabled and not PauseMenu.is_open:
			Input.set_mouse_mode(Input.MOUSE_MODE_CAPTURED)


func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseMotion:
		if _look_enabled:
			look((event as InputEventMouseMotion).relative)
	elif event is InputEventMouseButton and (event as InputEventMouseButton).is_pressed():
		if not _look_enabled and not PauseMenu.is_open:
			_capture_mouse()
	elif event.is_action_pressed("ui_cancel"):
		# Esc toggles the pointer: a second press takes it back, so look can
		# never end up stuck off if a click does not reach the window.
		if _look_enabled:
			_release_mouse()
		else:
			_capture_mouse()
	if event.is_action_pressed("interact") and interact_ray and interact_ray.is_colliding():
		var collider := interact_ray.get_collider()

		if collider is Cauldron:
			var result: Dictionary = collider.interact(held_item)
			print(result.get("message", ""))
			if result.get("success", false):
				if result.get("action") == "consume_held":
					held_item = null
				elif result.get("action") == "fill_bowl":
					held_item = result.get("item")
		elif collider.has_method("get_pickup_item"):
			held_item = collider.get_pickup_item()
			print("Agarraste: ", held_item.display_name)

## Turns the view by a mouse delta in pixels: yaw rotates the whole body,
## pitch only tilts the camera.
func look(relative: Vector2) -> void:
	rotate_y(-relative.x * MOUSE_SENSITIVITY)
	if camera == null:
		return
	_pitch = clampf(_pitch - relative.y * MOUSE_SENSITIVITY, -PITCH_LIMIT, PITCH_LIMIT)
	camera.rotation.x = _pitch


func _physics_process(delta: float) -> void:
	if not is_on_floor():
		velocity += get_gravity() * delta

	var input_dir: Vector2 = Input.get_vector("ui_left", "ui_right", "ui_up", "ui_down")
	var direction: Vector3 = (transform.basis * Vector3(input_dir.x, 0.0, input_dir.y)).normalized()
	if direction:
		velocity.x = direction.x * SPEED
		velocity.z = direction.z * SPEED
	else:
		velocity.x = move_toward(velocity.x, 0.0, SPEED)
		velocity.z = move_toward(velocity.z, 0.0, SPEED)

	move_and_slide()


func _capture_mouse() -> void:
	_look_enabled = true
	Input.set_mouse_mode(Input.MOUSE_MODE_CAPTURED)
	if Input.get_mouse_mode() != Input.MOUSE_MODE_CAPTURED:
		push_warning("Player: the pointer could not be captured; mouse-look still works, press Esc / click to toggle.")


func _release_mouse() -> void:
	_look_enabled = false
	Input.set_mouse_mode(Input.MOUSE_MODE_VISIBLE)
