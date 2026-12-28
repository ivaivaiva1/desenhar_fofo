extends Node

## Guarda as estrelas do jogador: uma por parte completada.

const SAVE_PATH := "user://progress.json"

## {"Candy/1": [1, 2, 5]}: as partes já completadas de cada fase.
var stars: Dictionary = {}
## Os doces já comidos em cada mapa: {"Candy": ["piece_start/candy1"]}
var candies: Dictionary = {}
## Os mapas onde a estrela dos doces já foi pega: ["Candy"]
var map_stars: Array = []
## Com quantas estrelas o jogador viu cada mapa pela última vez: {"Candy": 5}
var seen_stars: Dictionary = {}
## Estrelas de mentira para testar o mapa no editor. Não são salvas.
var test_stars: int = 0
var last_world: CurrentLevel.WORLDS = CurrentLevel.WORLDS.CANDY


func _ready() -> void:
	load_progress()


func add_star(world: CurrentLevel.WORLDS, level: int, part: int) -> void:
	if has_star(world, level, part): return
	var key := _key(world, level)
	if !stars.has(key): stars[key] = []
	stars[key].append(part)
	save_progress()


func has_star(world: CurrentLevel.WORLDS, level: int, part: int) -> bool:
	return stars.get(_key(world, level), []).has(part)


func is_level_complete(world: CurrentLevel.WORLDS, level: int) -> bool:
	return LevelLibrary.get_parts(world, level).all(
		func(part: int): return has_star(world, level, part)
	)


func total_stars() -> int:
	var total := test_stars
	for world in LevelLibrary.WORLDS:
		if has_map_star(world): total += 1
		for level in LevelLibrary.get_levels(world):
			# Só valem as partes que ainda existem na pasta.
			for part in LevelLibrary.get_parts(world, level):
				if has_star(world, level, part): total += 1
	return total


func is_world_open(world: CurrentLevel.WORLDS) -> bool:
	return total_stars() >= LevelLibrary.stars_to_open(world)


func add_candy(world: CurrentLevel.WORLDS, candy_id: String) -> void:
	if has_candy(world, candy_id): return
	var key := LevelLibrary.world_folder(world)
	if !candies.has(key): candies[key] = []
	candies[key].append(candy_id)
	save_progress()


func has_candy(world: CurrentLevel.WORLDS, candy_id: String) -> bool:
	return candies.get(LevelLibrary.world_folder(world), []).has(candy_id)


func add_map_star(world: CurrentLevel.WORLDS) -> void:
	if has_map_star(world): return
	map_stars.append(LevelLibrary.world_folder(world))
	save_progress()


func has_map_star(world: CurrentLevel.WORLDS) -> bool:
	return map_stars.has(LevelLibrary.world_folder(world))


func get_seen_stars(world: CurrentLevel.WORLDS) -> int:
	return seen_stars.get(LevelLibrary.world_folder(world), 0)


func set_seen_stars(world: CurrentLevel.WORLDS, amount: int) -> void:
	seen_stars[LevelLibrary.world_folder(world)] = amount
	save_progress()


func set_last_world(world: CurrentLevel.WORLDS) -> void:
	if last_world == world: return
	last_world = world
	save_progress()


func save_progress() -> void:
	var file := FileAccess.open(SAVE_PATH, FileAccess.WRITE)
	if file == null:
		push_error("Não foi possível salvar o progresso.")
		return
	file.store_string(JSON.stringify({
		"last_world": LevelLibrary.world_folder(last_world),
		"stars": stars,
		"candies": candies,
		"map_stars": map_stars,
		"seen_stars": seen_stars
	}, "\t"))


func load_progress() -> void:
	if !FileAccess.file_exists(SAVE_PATH): return
	var data = JSON.parse_string(FileAccess.get_file_as_string(SAVE_PATH))
	if !(data is Dictionary):
		push_error("O arquivo de progresso está estragado: " + SAVE_PATH)
		return
	
	for key in data.get("stars", {}):
		# O JSON devolve todo número com vírgula, e aqui as partes são inteiras.
		stars[key] = data["stars"][key].map(func(part): return int(part))
	candies = data.get("candies", {})
	map_stars = data.get("map_stars", [])
	for key in data.get("seen_stars", {}):
		seen_stars[key] = int(data["seen_stars"][key])
	for world in LevelLibrary.WORLDS:
		if LevelLibrary.world_folder(world) == data.get("last_world"): last_world = world


func _key(world: CurrentLevel.WORLDS, level: int) -> String:
	return LevelLibrary.world_folder(world) + "/" + str(level)
