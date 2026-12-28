class_name LevelLibrary

## Encontra as fases pelas pastas: Levels/<Mundo>/Level 1/Part 1.tscn
## Para criar uma parte ou uma fase nova, basta criar o arquivo na pasta certa.

const LEVELS_PATH := "res://Levels/"

## A pasta de cada mundo e quantas estrelas, no total, abrem ele.
const WORLDS := {
	CurrentLevel.WORLDS.CANDY: {"folder": "Candy", "stars_to_open": 0},
	CurrentLevel.WORLDS.SPACE: {"folder": "Space", "stars_to_open": 22},
}


static func world_folder(world: CurrentLevel.WORLDS) -> String:
	return WORLDS[world]["folder"]


static func stars_to_open(world: CurrentLevel.WORLDS) -> int:
	return WORLDS[world]["stars_to_open"]


static func map_path(world: CurrentLevel.WORLDS) -> String:
	return LEVELS_PATH + world_folder(world) + "/Map.tscn"


static func level_folder(world: CurrentLevel.WORLDS, level: int) -> String:
	return LEVELS_PATH + world_folder(world) + "/Level " + str(level)


static func part_path(world: CurrentLevel.WORLDS, level: int, part: int) -> String:
	return level_folder(world, level) + "/Part " + str(part) + ".tscn"


## Os números das partes que existem na pasta da fase, em ordem.
static func get_parts(world: CurrentLevel.WORLDS, level: int) -> Array[int]:
	return _find_numbers(level_folder(world, level), "Part ", ".tscn")


## Os números das fases que existem na pasta do mundo, em ordem.
static func get_levels(world: CurrentLevel.WORLDS) -> Array[int]:
	return _find_numbers(LEVELS_PATH + world_folder(world), "Level ", "/")


static func _find_numbers(folder: String, prefix: String, suffix: String) -> Array[int]:
	var numbers: Array[int] = []
	# ResourceLoader, e não DirAccess, porque no jogo exportado os arquivos mudam de nome.
	for entry in ResourceLoader.list_directory(folder):
		if !entry.begins_with(prefix) or !entry.ends_with(suffix): continue
		var number := entry.trim_prefix(prefix).trim_suffix(suffix)
		if number.is_valid_int(): numbers.append(int(number))
	numbers.sort()
	return numbers
