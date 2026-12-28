extends MapEntrance
class_name WorldGate

## A porta para outro mundo. Abre com uma quantidade total de estrelas.

@export var target_world: CurrentLevel.WORLDS

@onready var door: Sprite2D = %door
@onready var price: Node2D = %price
@onready var price_label: Label = %price_label
@onready var price_star: StarRow = %price_star

var shake_tween: Tween


func _ready() -> void:
	super()
	price_star.set_stars([true])
	price_label.text = str(LevelLibrary.stars_to_open(target_world))
	refresh()


func refresh() -> void:
	price.visible = !is_open()
	door.modulate = Color.WHITE if is_open() else Color(0.45, 0.4, 0.5)


func is_open() -> bool:
	return Progress.is_world_open(target_world)


func enter(_map: WorldMap) -> void:
	CurrentLevel.previous_world = CurrentLevel.current_world
	CurrentLevel.current_level = 0
	SceneTransition.change_scene(
		LevelLibrary.map_path(target_world), get_global_transform_with_canvas().origin
	)


func refuse() -> void:
	if shake_tween: shake_tween.kill()
	price.scale = Vector2.ONE
	shake_tween = create_tween()
	shake_tween.tween_property(price, "scale", Vector2.ONE * 1.4, 0.1)
	for offset in [-10.0, 10.0, -6.0, 6.0, 0.0]:
		shake_tween.tween_property(door, "position:x", offset, 0.06)
	shake_tween.tween_property(price, "scale", Vector2.ONE, 0.15)


func set_hovered(hovered: bool) -> void:
	price.modulate = Color(1.3, 1.3, 1.3) if hovered else Color.WHITE
