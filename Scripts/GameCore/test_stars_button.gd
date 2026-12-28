extends Button

## Botão de teste: ganha todas as estrelas da fase de uma vez. Não existe no jogo exportado.

@onready var level_manager: LevelManager = get_parent()


func _ready() -> void:
	if !OS.has_feature("editor"):
		queue_free()
		return
	pressed.connect(level_manager.win_whole_level)
