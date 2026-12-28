extends Node2D
class_name LoadLevel

@onready var level_manager: LevelManager = get_parent()

@export_group("Só para testar abrindo esta cena direto")
@export var current_world: CurrentLevel.WORLDS = CurrentLevel.WORLDS.CANDY
@export var level: int = 1
@export var part: int = 1

var level_instance: Level 
var enviorement_instance: Node2D


func _ready() -> void:
	# Quem vem do mapa já escolheu a fase.
	if CurrentLevel.current_level == 0:
		CurrentLevel.current_world = current_world
		CurrentLevel.current_level = level
		CurrentLevel.current_part = part
	spawn_level()
	spawn_enviorement()


func spawn_level():
	var level_path := LevelLibrary.part_path(
		CurrentLevel.current_world, CurrentLevel.current_level, CurrentLevel.current_part
	)
	var packed_level: PackedScene = load(level_path)
	level_instance = packed_level.instantiate()
	level_manager.add_child.call_deferred(level_instance)
	level_instance.global_position = Vector2.ZERO
	level_instance.start(level_manager)


## Carrega a próxima parte da fase. Devolve false quando a fase acabou.
func load_next_part() -> bool:
	var next_part := find_next_part()
	if next_part == 0: return false
	CurrentLevel.current_part = next_part
	spawn_level()
	return true


## Sem ser replay, passa direto pelas partes que já têm estrela.
func find_next_part() -> int:
	var world := CurrentLevel.current_world
	var current_level := CurrentLevel.current_level
	for number in LevelLibrary.get_parts(world, current_level):
		if number <= CurrentLevel.current_part: continue
		if CurrentLevel.is_replay or !Progress.has_star(world, current_level, number):
			return number
	return 0


var candy_enviorement: PackedScene = preload("uid://bjiygpavx67dp")
var space_enviorement: PackedScene = preload("uid://cpgoaknm65vp5")
func spawn_enviorement():
	var target_enviorement: PackedScene
	match CurrentLevel.current_world:
		CurrentLevel.WORLDS.CANDY:
			target_enviorement = candy_enviorement
		CurrentLevel.WORLDS.SPACE:
			target_enviorement = space_enviorement
	if target_enviorement == null: return
	enviorement_instance = target_enviorement.instantiate()
	level_manager.add_child.call_deferred(enviorement_instance)
	enviorement_instance.global_position = Vector2.ZERO


func free_level():
	level_instance.queue_free()
	level_instance = null
