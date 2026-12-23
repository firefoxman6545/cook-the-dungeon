class_name PauseMenu
extends Control

## Pause menu: Esc toggles the tree pause. Buttons: Continue (resume),
## Settings (placeholder), Quit (exit the game).
## Instance this scene under the game root (World) so it lives outside
## the paused world.

## Where "Quit" goes. Leave empty to quit the game entirely.
@export_file("*.tscn") var quit_scene_path: String = ""

## True while the menu is on screen. Other nodes (e.g. the player's focus
## recapture) ask this before grabbing the pointer, so the cursor is never
## fought over: menu open -> pointer free, menu closed -> pointer captured.
static var is_open: bool = false


func _ready() -> void:
	# Must keep working while the tree is paused.
	process_mode = Node.PROCESS_MODE_ALWAYS
	visible = false
	is_open = false


func _notification(what: int) -> void:
	# If the user clicks away and back while the menu is open, take the
	# pointer again (the OS drops capture on focus change).
	if what == NOTIFICATION_APPLICATION_FOCUS_IN or what == NOTIFICATION_WM_WINDOW_FOCUS_IN:
		if is_open:
			Input.set_mouse_mode(Input.MOUSE_MODE_VISIBLE)


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_cancel"):
		toggle_pause()


func toggle_pause() -> void:
	var new_paused: bool = not get_tree().paused
	get_tree().paused = new_paused
	_show(new_paused)


func _show(open: bool) -> void:
	is_open = open
	visible = open
	if open:
		Input.set_mouse_mode(Input.MOUSE_MODE_VISIBLE)
	else:
		Input.set_mouse_mode(Input.MOUSE_MODE_CAPTURED)


func _on_continue_button_pressed() -> void:
	if get_tree().paused:
		toggle_pause()


func _on_settings_button_pressed() -> void:
	pass  # Placeholder: settings panel not implemented yet.


func _on_quit_button_pressed() -> void:
	get_tree().paused = false  # Unpause first, or the next scene stays frozen.
	if quit_scene_path != "":
		get_tree().change_scene_to_file(quit_scene_path)
	else:
		get_tree().quit()


# Backwards-compatible alias: the original template called this name.
func _on_resume_button_pressed() -> void:
	_on_continue_button_pressed()
