extends MapEntrance
class_name LevelHole

## Uma fase do mapa: um buraco de golfe com a bandeira do número dela.

@export var level: int = 1
## Fase escondida: a bandeira mostra "?" no lugar do número.
@export var is_secret: bool = false

@onready var flag: Node2D = %flag
@onready var flag_cloth: Polygon2D = %flag_cloth
@onready var level_label: Label = %level_label
@onready var star_row: StarRow = %star_row

const COMPLETE_COLOR := Color("ffd23f")

var world: CurrentLevel.WORLDS
var flag_tween: Tween


func start(map_world: CurrentLevel.WORLDS) -> void:
	world = map_world
	level_label.text = "?" if is_secret else str(level)
	star_row.set_level_stars(world, level)
	if Progress.is_level_complete(world, level): flag_cloth.color = COMPLETE_COLOR


func is_open() -> bool:
	return !LevelLibrary.get_parts(world, level).is_empty()


func enter(_map: WorldMap) -> void:
	CurrentLevel.current_world = world
	CurrentLevel.current_level = level
	CurrentLevel.is_replay = Progress.is_level_complete(world, level)
	CurrentLevel.current_part = 0
	for part in LevelLibrary.get_parts(world, level):
		if CurrentLevel.is_replay or !Progress.has_star(world, level, part):
			CurrentLevel.current_part = part
			break
	SceneTransition.change_scene(
		"res://Scenes/level_manager.tscn", get_global_transform_with_canvas().origin
	)


func set_hovered(hovered: bool) -> void:
	if flag_tween: flag_tween.kill()
	flag_tween = create_tween()
	flag_tween.tween_property(flag, "scale", Vector2.ONE * (1.25 if hovered else 1.0), 0.15)
