extends Node2D
class_name MapEntrance

## Um lugar do mapa onde o Bob entra: ele rola até aqui e, se parar em cima, entra.

## Parar a menos desta distância conta como "aqui".
@export var radius: float = 75.0
## O desenho acima do chão (bandeira, porta), que também dá para clicar.
@export var click_area := Rect2(-15, -180, 140, 180)
## Onde o Bob aparece ao sair, em relação à entrada.
@export var exit_offset := Vector2(0, 200)
## Onde o Bob para ao chegar, em relação à entrada.
@export var stop_offset := Vector2.ZERO


func _ready() -> void:
	add_to_group("MapEntrance")


func has_point(point: Vector2) -> bool:
	return global_position.distance_to(point) <= radius


func is_clicked_at(point: Vector2) -> bool:
	return has_point(point) or click_area.has_point(to_local(point))


func is_open() -> bool:
	return true


## Chamado quando o Bob já sumiu dentro da entrada.
func enter(_map: WorldMap) -> void:
	pass


## Chamado quando o Bob chega e está fechado.
func refuse() -> void:
	pass


## Chamado quando o mouse entra ou sai de cima.
func set_hovered(_hovered: bool) -> void:
	pass
