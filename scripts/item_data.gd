class_name ItemData
extends Resource

enum Type { INGREDIENT, BOWL_EMPTY, DISH }

@export var id: StringName
@export var display_name: String
@export var type: Type = Type.INGREDIENT
@export var color: Color = Color.WHITE
