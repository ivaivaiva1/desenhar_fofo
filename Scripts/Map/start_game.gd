extends Node

## Primeira cena do jogo: abre o mapa do último mundo visitado.


func _ready() -> void:
	get_tree().change_scene_to_file.call_deferred(LevelLibrary.map_path(Progress.last_world))
