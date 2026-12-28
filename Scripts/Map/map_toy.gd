extends Node2D
class_name MapToy

## Alguma coisa do mapa que reage ao Bob.


func _ready() -> void:
	add_to_group("MapToy")


## Chamado todo quadro, menos enquanto o Bob entra, sai ou quica.
func update_toy(_map: WorldMap) -> void:
	pass


## Chamado quando o Bob para. Devolve true se o brinquedo cuidou dele.
func bob_stopped(_map: WorldMap) -> bool:
	return false
