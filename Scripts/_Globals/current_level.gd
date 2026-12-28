extends Node

## Onde o jogador está agora. O mapa preenche antes de abrir a fase.
## current_level == 0 quer dizer que nenhuma fase foi escolhida ainda.
var current_world: WORLDS = WORLDS.LOBBY
var current_level: int = 0
var current_part: int = 0

## Fase já completa: joga todas as partes de novo, em ordem.
var is_replay: bool = false

## Mundo de onde o Bob veio ao atravessar uma porta, para ele sair da porta certa.
var previous_world: WORLDS = WORLDS.LOBBY

var level_manager: LevelManager

# A ordem destes valores está salva dentro das cenas: só acrescente no final.
enum WORLDS {
	LOBBY,
	CANDY,
	SPACE,
	SNOW
}
