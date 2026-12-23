extends StaticBody3D
class_name Cauldron
enum State { EMPTY, READY, RUINED }

@export var recipes: Array[RecipeData] = []
@export var liquid_mesh: MeshInstance3D
@export var ruined_dish: ItemData

var state: State = State.EMPTY
var current_ingredients: Array[StringName] = []
var result_dish: ItemData = null

func _ready() -> void:
	if liquid_mesh:
		liquid_mesh.visible = false

func interact(held_item: ItemData) -> Dictionary:
	if state == State.READY or state == State.RUINED:
		if held_item == null or held_item.type != ItemData.Type.BOWL_EMPTY:
			return {
				"success": false,
				"message": "Necesitas un bowl vacío para sacar la comida"
			}
		var dish: ItemData = result_dish if state == State.READY else ruined_dish
		_reset_cauldron()
		return {
			"success": true,
			"action": "fill_bowl",
			"item": dish,
			"message": "Sacaste: %s" % dish.display_name
		}

	if state == State.EMPTY:
		if held_item == null:
			return {"success": false, "message": "No tienes nada en la mano"}
		if held_item.type != ItemData.Type.INGREDIENT:
			return {"success": false, "message": "Solo puedes echar ingredientes"}
		if current_ingredients.size() >= 3:
			return {"success": false, "message": "El caldero ya tiene 3 ingredientes"}

		current_ingredients.append(held_item.id)
		_set_liquid_color(held_item.color)

		if current_ingredients.size() == 3:
			_evaluate_recipe()

		return {
			"success": true,
			"action": "consume_held",
			"message": "Ingrediente %d/3: %s" % [current_ingredients.size(), held_item.display_name]
		}

	return {"success": false, "message": ""}

func _evaluate_recipe() -> void:
	var sorted_current := current_ingredients.duplicate()
	sorted_current.sort()

	for recipe in recipes:
		if recipe == null or recipe.result_dish == null:
			continue
		var sorted_recipe := recipe.ingredients.duplicate()
		sorted_recipe.sort()
		if sorted_current == sorted_recipe:
			state = State.READY
			result_dish = recipe.result_dish
			_set_liquid_color(result_dish.color)
			return

	state = State.RUINED
	_set_liquid_color(Color(0.15, 0.12, 0.1))

func _reset_cauldron() -> void:
	state = State.EMPTY
	current_ingredients.clear()
	result_dish = null
	if liquid_mesh:
		liquid_mesh.visible = false

func _set_liquid_color(new_color: Color) -> void:
	if not liquid_mesh:
		return
	liquid_mesh.visible = true
	var mat := StandardMaterial3D.new()
	mat.albedo_color = new_color
	liquid_mesh.material_override = mat
